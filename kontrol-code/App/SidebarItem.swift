import Foundation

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
