# Kontrol Code

Aplicación nativa de macOS para **aprender Swift resolviendo retos**. Cada reto tiene un enunciado,
un editor, tests automáticos que se ejecutan **en tu Mac** con tu toolchain de Swift y, de forma
opcional, una revisión pedagógica con **Apple Intelligence** (en el dispositivo).

> La IA aconseja. Los tests determinan el resultado funcional.

## Características

- 20 retos originales en 4 rutas: Fundamentos, Swift idiomático, Swift avanzado y Testing.
- Ejecución local con Swift Package Manager y Swift Testing: sin servidores ni cuentas.
- Resultados por test, errores de compilación con número de línea y detección de bucles infinitos.
- Pistas progresivas (nunca se muestra la solución completa).
- Progreso guardado localmente con SwiftData.
- Mentor opcional con Foundation Models (desactivado por defecto).

## Requisitos

| Requisito | Versión |
| --- | --- |
| macOS | 26 o posterior |
| Xcode (para compilar la app) | 26 o posterior |
| Toolchain de Swift (para ejecutar los retos) | 6.0 o posterior (Xcode, Command Line Tools o swiftly) |
| Apple Intelligence (opcional) | Mac compatible con Apple Intelligence activado |

La app busca `swift` con `xcrun --find swift` y, si no lo encuentra, en `~/.swiftly/bin/swift`.

## Compilar y ejecutar

1. Clona el repositorio y abre `Untitled Project.xcodeproj` en Xcode.
2. En *Signing & Capabilities* elige tu propio equipo de desarrollo (o "Sign to Run Locally").
3. Ejecuta el esquema **Untitled Project** (⌘R).

La primera ejecución de un reto tarda más porque SwiftPM compila el paquete; las siguientes
reutilizan la compilación incremental.

## Tests

```sh
xcodebuild test -project "Untitled Project.xcodeproj" -scheme "Untitled Project" -destination "platform=macOS"
```

- `KontrolCodeTests` (Swift Testing): núcleo, parser de retos, catálogo, ejecutor, progreso y mentor.
  Las pruebas con la etiqueta `integration` compilan y ejecutan **cada reto real** con el toolchain
  local: la solución de referencia debe pasar y la plantilla inicial debe fallar.
- `KontrolCodeUITests` (XCUITest): recorrido principal con servicios simulados (`-uiTesting`).

## Estructura

```
Untitled Project/
├── App/          Punto de entrada, estado global y navegación
├── Core/         Lógica sin UI: retos, ejecutor, progreso, mentor, Markdown
├── Features/     Pantallas SwiftUI (Inicio, Retos, Laboratorio, Revisión, Progreso, Ajustes)
└── Content/      Retos en formato .challenge
```

## Documentación

- [Cómo contribuir y formato de los retos](CONTRIBUTING.md)
- [Privacidad](PRIVACY.md)
- [Modelo de seguridad del ejecutor](docs/SECURITY.md)

## Licencia

Pendiente de definir por el autor del proyecto (los retos declaran MIT en sus metadatos).
