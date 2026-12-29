import AppKit

/// Tareas que deben ocurrir de forma síncrona justo antes de que la app termine.
final class AppDelegate: NSObject, NSApplicationDelegate {
    /// Se asigna desde la escena; es débil para no alargar la vida del modelo.
    weak var model: AppModel?

    func applicationWillTerminate(_ notification: Notification) {
        // 1. Guarda el código que aún esperaba el guardado diferido del editor.
        model?.flushPendingSaves()
        // 2. Mata los procesos de compilación o de tests que sigan en marcha.
        ProcessGroupRegistry.shared.terminateAll()
    }
}
