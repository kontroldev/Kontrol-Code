import Foundation
import Observation

/// Estado global de la app: catálogo, servicios y navegación.
@MainActor
@Observable
final class AppModel {
    private(set) var catalog: ChallengeCatalog?
    private(set) var catalogError: String?
    private(set) var toolchainStatus: ToolchainStatus = .checking
    /// `true` si el almacén de progreso no se pudo abrir y se usa uno en memoria.
    let isProgressStorageTemporary: Bool

    var selection: SidebarItem? = .home {
        didSet { if oldValue != selection { path = [] } }
    }
    var path: [Route] = []

    /// Último resultado de cada reto en esta sesión, con el código que se evaluó.
    private(set) var lastRuns: [String: (report: RunReport, code: String)] = [:]
    private(set) var runningChallengeID: String?

    let runner: any ChallengeRunning
    /// Claves de los proveedores externos (Llavero en la app real).
    let credentials: any CredentialStore
    /// Inicio de sesión con GitHub; vive aquí para que no dependa del ciclo de vida de las vistas.
    let githubLogin: GitHubLoginController
    /// Mentor fijo para tests: si existe, sustituye a cualquier proveedor.
    private let mentorOverride: (any MentorProvider)?

    /// Comprobación del toolchain en curso; evita lanzar varias a la vez.
    @ObservationIgnored private var toolchainCheck: Task<Void, Never>?
    /// Guardados diferidos pendientes (p. ej. el código del editor), por clave.
    @ObservationIgnored private var pendingSaves: [String: () -> Void] = [:]

    init(
        runner: any ChallengeRunning = ChallengeRunner(workspaceRoot: ChallengeRunner.defaultWorkspaceRoot()),
        mentor: (any MentorProvider)? = nil,
        credentials: any CredentialStore = KeychainCredentialStore(),
        isProgressStorageTemporary: Bool = false,
        catalogLoader: () throws -> ChallengeCatalog = { try ChallengeCatalogLoader.load() }
    ) {
        self.runner = runner
        self.mentorOverride = mentor
        self.credentials = credentials
        self.githubLogin = GitHubLoginController(credentials: credentials)
        self.isProgressStorageTemporary = isProgressStorageTemporary
        do {
            catalog = try catalogLoader()
        } catch let error as ChallengeCatalogError {
            catalogError = error.description
        } catch {
            catalogError = error.localizedDescription
        }
    }

    func open(_ route: Route) {
        path.append(route)
    }

    func openChallenge(_ id: String, from section: SidebarItem = .challenges) {
        selection = section
        path = [.challenge(id)]
    }

    func lastRun(for challengeID: String) -> (report: RunReport, code: String)? {
        lastRuns[challengeID]
    }

    var isRunning: Bool { runningChallengeID != nil }

    /// Mentor de un proveedor, con el modelo configurado en Ajustes.
    func mentor(for kind: MentorProviderKind) -> any MentorProvider {
        if let mentorOverride { return mentorOverride }
        guard kind.isRemote else { return AppleIntelligenceMentor() }
        return RemoteMentor(kind: kind, model: MentorPreferences.model(for: kind), credentials: credentials)
    }

    /// Ejecuta los tests de un reto. Solo se permite una ejecución a la vez.
    func run(_ challenge: Challenge, code: String) async -> RunReport? {
        guard runningChallengeID == nil else { return nil }
        runningChallengeID = challenge.id
        defer { runningChallengeID = nil }
        let report = await runner.run(challenge: challenge, code: code)
        lastRuns[challenge.id] = (report, code)
        if case .toolchainUnavailable(let reason) = report.outcome {
            toolchainStatus = .unavailable(reason)
        }
        return report
    }

    /// Busca el toolchain. Si ya hay una comprobación en marcha, espera a esa en lugar de
    /// lanzar otra (evita que dos resultados compitan por `toolchainStatus`).
    func checkToolchain() async {
        if let toolchainCheck {
            await toolchainCheck.value
            return
        }
        let task = Task { await performToolchainCheck() }
        toolchainCheck = task
        await task.value
        toolchainCheck = nil
    }

    private func performToolchainCheck() async {
        toolchainStatus = .checking
        do {
            let locator = ToolchainLocator(
                executor: POSIXProcessExecutor(),
                environment: ChallengeRunner.childEnvironment()
            )
            let toolchain = try await locator.locate()
            toolchainStatus = .ready(toolchain.version)
        } catch let error as ToolchainError {
            toolchainStatus = .unavailable(error.description)
        } catch {
            toolchainStatus = .unavailable(error.localizedDescription)
        }
    }

    // MARK: - Guardados pendientes

    /// Registra un guardado que debe ejecutarse si la app termina antes de que se haga solo.
    func setPendingSave(for key: String, _ save: @escaping () -> Void) {
        pendingSaves[key] = save
    }

    func removePendingSave(for key: String) {
        pendingSaves[key] = nil
    }

    /// Ejecuta todos los guardados pendientes. Se llama al terminar la app.
    func flushPendingSaves() {
        let saves = pendingSaves.values
        pendingSaves.removeAll()
        saves.forEach { $0() }
    }
}
