import XCTest

/// Recorrido principal de la app con servicios simulados (`-uiTesting`): datos en memoria,
/// ejecutor determinista y mentor de prueba. No depende del toolchain ni de Apple Intelligence.
final class KontrolCodeUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    /// `XCUIApplication` está aislado al actor principal; se lanza desde cada test
    /// (también aislado) para evitar avisos de concurrencia en Swift 6.
    @MainActor
    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        // Los textos que se comprueban están en español: se fija el idioma de la app.
        app.launchArguments = ["-uiTesting", "-AppleLanguages", "(es)", "-AppleLocale", "es_ES"]
        app.launch()
        return app
    }

    func testZZTempEnv() throws {
        for (k, v) in ProcessInfo.processInfo.environment where k.contains("PERFC") || k.contains("DYLD") || k.contains("XCT") {
            print("ENVDUMP \(k)=\(v)")
        }
    }

    @MainActor
    func testHomeShowsNextStepAndProgress() throws {
        let app = launchApp()
        XCTAssertTrue(app.staticTexts["Tu siguiente paso"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["0 / 20"].exists, "El progreso debe reflejar los 20 retos del catálogo")
        XCTAssertTrue(app.buttons["continueButton"].exists)
        XCTAssertFalse(app.staticTexts["Python · Próximamente"].exists)
    }

    @MainActor
    func testSolvingAChallengeUpdatesProgress() throws {
        let app = launchApp()
        // Abre el primer reto desde "Tu siguiente paso".
        let continueButton = app.buttons["continueButton"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 10))
        continueButton.click()

        XCTAssertTrue(app.staticTexts["Enunciado"].waitForExistence(timeout: 10))
        let reviewButton = app.buttons["reviewButton"]
        XCTAssertFalse(reviewButton.isEnabled, "No se puede pedir revisión sin ejecutar los tests")

        // El ejecutor simulado aprueba cualquier código distinto de la plantilla.
        let editor = app.textViews["codeEditor"]
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        editor.click()
        editor.typeText("\n// mi solución")

        app.buttons["runTestsButton"].click()
        XCTAssertTrue(app.staticTexts["2 / 2 OK"].waitForExistence(timeout: 10))
        XCTAssertTrue(reviewButton.isEnabled)

        reviewButton.click()
        XCTAssertTrue(app.staticTexts["Revisión de tu solución"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["La IA aconseja. Los tests determinan el resultado funcional."].exists)

        // Vuelve a Inicio (pasando por otra sección para salir de la pila de navegación)
        // y comprueba que el reto cuenta como completado.
        app.outlines.staticTexts["Mi progreso"].click()
        app.outlines.staticTexts["Inicio"].click()
        XCTAssertTrue(app.staticTexts["1 / 20"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testHintsAreRevealedOneByOne() throws {
        let app = launchApp()
        let continueButton = app.buttons["continueButton"]
        XCTAssertTrue(continueButton.waitForExistence(timeout: 10))
        continueButton.click()

        let hintButton = app.buttons["hintButton"]
        XCTAssertTrue(hintButton.waitForExistence(timeout: 10))
        hintButton.click()
        XCTAssertTrue(app.staticTexts["Pista conceptual"].waitForExistence(timeout: 5))
        hintButton.click()
        XCTAssertTrue(app.staticTexts["Pista 2"].waitForExistence(timeout: 5))
        XCTAssertFalse(hintButton.isEnabled, "No hay más pistas que mostrar")
    }
}
