/// Estado del toolchain mostrado en la interfaz.
enum ToolchainStatus: Equatable {
    case checking
    case ready(SwiftVersion)
    case unavailable(String)
}
