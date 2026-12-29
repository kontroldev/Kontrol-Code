import Foundation
import Observation

/// Secciones de la barra lateral.
enum SidebarItem: String, Hashable, CaseIterable, Identifiable {
    case home
    case challenges
    case progress
    case settings

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .home: LocalizedStringResource("Inicio", comment: "Sidebar item and screen title: home screen")
        case .challenges: LocalizedStringResource("Retos", comment: "Sidebar item and screen title: list of coding challenges")
        case .progress: LocalizedStringResource("Mi progreso", comment: "Sidebar item and screen title: the learner's progress")
        case .settings: LocalizedStringResource("Ajustes", comment: "Sidebar item and screen title: app settings")
        }
    }

    var systemImage: String {
        switch self {
        case .home: "house"
        case .challenges: "list.bullet.rectangle"
        case .progress: "chart.bar"
        case .settings: "gearshape"
        }
    }
}

/// Destinos de navegación dentro de una sección.
enum Route: Hashable {
    case challenge(String)
    case review(String)
}

/// Estado del toolchain mostrado en la interfaz.
enum ToolchainStatus: Equatable {
    case checking
    case ready(SwiftVersion)
    case unavailable(String)
}

/// Estado global de la app: catálogo, servicios y navegación.
@MainActor
@Observable
final class AppModel {
    private(set) var catalog: ChallengeCatalog?
    private(set) var catalogError: String?
    private(set) var toolchainStatus: ToolchainStatus = .checking

    var selection: SidebarItem? = .home {
        didSet { if oldValue != selection { path = [] } }
    }
    var path: [Route] = []

    /// Último resultado de cada reto en esta sesión, con el código que se evaluó.
    private(set) var lastRuns: [String: (report: RunReport, code: String)] = [:]
    private(set) var runningChallengeID: String?

    let runner: any ChallengeRunning
    let mentor: any MentorProvider

    init(
        runner: any ChallengeRunning = ChallengeRunner(workspaceRoot: ChallengeRunner.defaultWorkspaceRoot()),
        mentor: any MentorProvider = AppleIntelligenceMentor(),
        catalogLoader: () throws -> ChallengeCatalog = { try ChallengeCatalogLoader.load() }
    ) {
        self.runner = runner
        self.mentor = mentor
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

    func checkToolchain() async {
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
}
