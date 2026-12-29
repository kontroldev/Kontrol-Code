import SwiftUI

/// Estructura principal: barra lateral + contenido con navegación por pila.
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        NavigationSplitView {
            List(selection: $model.selection) {
                Section("Aprendizaje") {
                    ForEach([SidebarItem.home, .challenges, .progress]) { item in
                        Label(item.title, systemImage: item.systemImage).tag(item)
                    }
                }
                Section("Workspace") {
                    Label("Swift", systemImage: "swift")
                        .foregroundStyle(.tint)
                        .selectionDisabled()
                }
                Section {
                    Label(SidebarItem.settings.title, systemImage: SidebarItem.settings.systemImage)
                        .tag(SidebarItem.settings)
                }
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 210)
            .safeAreaInset(edge: .bottom) {
                LocalModeFooter(toolchain: model.toolchainStatus)
            }
        } detail: {
            NavigationStack(path: $model.path) {
                rootContent
                    .navigationDestination(for: Route.self) { route in
                        destination(for: route)
                    }
            }
        }
        .task {
            await model.checkToolchain()
        }
    }

    @ViewBuilder
    private var rootContent: some View {
        if let catalog = model.catalog {
            switch model.selection ?? .home {
            case .home: HomeView(catalog: catalog)
            case .challenges: ChallengeListView(catalog: catalog)
            case .progress: ProgressScreen(catalog: catalog)
            case .settings: SettingsView()
            }
        } else {
            ContentUnavailableView(
                "No se pudieron cargar los retos",
                systemImage: "exclamationmark.triangle",
                description: Text(model.catalogError ?? "Error desconocido")
            )
        }
    }

    @ViewBuilder
    private func destination(for route: Route) -> some View {
        switch route {
        case .challenge(let id):
            if let challenge = model.catalog?.challenge(id: id) {
                ChallengeLabView(challenge: challenge).id(id)
            }
        case .review(let id):
            if let challenge = model.catalog?.challenge(id: id) {
                ReviewView(challenge: challenge)
            }
        }
    }
}
