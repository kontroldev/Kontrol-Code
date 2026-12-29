import SwiftData
import SwiftUI

@main
struct KontrolCodeApp: App {
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    @State private var model: AppModel
    private let container: ModelContainer

    init() {
        let isUITesting = ProcessInfo.processInfo.arguments.contains(LaunchArguments.uiTesting)
        let progressStore = ProgressContainerFactory.make(inMemory: isUITesting)
        container = progressStore.container
        #if DEBUG
        if isUITesting {
            _model = State(initialValue: AppModel(
                runner: UITestingRunner(),
                mentor: UITestingMentor(),
                credentials: InMemoryCredentialStore(),
                isProgressStorageTemporary: progressStore.isTemporary
            ))
            return
        }
        #endif
        _model = State(initialValue: AppModel(isProgressStorageTemporary: progressStore.isTemporary))
    }

    var body: some Scene {
        WindowGroup("Kontrol Code") {
            RootView()
                .environment(model)
                .frame(minWidth: 980, minHeight: 640)
                .onAppear { appDelegate.model = model }
        }
        .modelContainer(container)
        .commands {
            SidebarCommands()
        }
    }
}
