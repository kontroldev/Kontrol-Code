import SwiftData
import SwiftUI

@main
struct KontrolCodeApp: App {
    @State private var model: AppModel
    private let container: ModelContainer

    init() {
        let isUITesting = ProcessInfo.processInfo.arguments.contains(LaunchArguments.uiTesting)
        container = Self.makeContainer(inMemory: isUITesting)
        #if DEBUG
        if isUITesting {
            _model = State(initialValue: AppModel(runner: UITestingRunner(), mentor: UITestingMentor()))
            return
        }
        #endif
        _model = State(initialValue: AppModel())
    }

    var body: some Scene {
        WindowGroup("Kontrol Code") {
            RootView()
                .environment(model)
                .frame(minWidth: 980, minHeight: 640)
        }
        .modelContainer(container)
        .commands {
            SidebarCommands()
        }
    }

    private static func makeContainer(inMemory: Bool) -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        do {
            return try ModelContainer(for: ChallengeProgress.self, configurations: configuration)
        } catch {
            // Si el almacén está dañado, la app sigue funcionando en memoria en lugar de cerrarse.
            let fallback = ModelConfiguration(isStoredInMemoryOnly: true)
            do {
                return try ModelContainer(for: ChallengeProgress.self, configurations: fallback)
            } catch {
                fatalError("No se pudo crear el almacén de progreso: \(error)")
            }
        }
    }
}

enum LaunchArguments {
    /// Arranca con datos en memoria y servicios simulados para los tests de interfaz.
    static let uiTesting = "-uiTesting"
}
