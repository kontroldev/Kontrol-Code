<div align="center">

# Kontrol Code

**Aprende Swift. Practica. Mejora con cada reto.**

Una aplicación nativa para macOS dedicada al aprendizaje práctico de Swift.

![Platform](https://img.shields.io/badge/Platform-macOS%2026%2B-000000?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-6%2B-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-007AFF?logo=swift&logoColor=white)
![Swift Testing](https://img.shields.io/badge/Swift%20Testing-34C759?logo=swift&logoColor=white)
![Idiomas](https://img.shields.io/badge/Idiomas-ES%20%7C%20EN-5856D6)
![Status](https://img.shields.io/badge/Estado-En%20desarrollo-orange)

Un proyecto de [Kontrol App Studio](https://github.com/kontroldev).

</div>

---

## Sobre el proyecto

Kontrol Code nace con el objetivo de convertir el aprendizaje de Swift en una práctica habitual, accesible y estructurada. Una aplicación pensada para quienes están empezando a programar, quieren consolidar sus conocimientos o desean profundizar en el lenguaje.

Cada reto tiene un enunciado, un editor y tests automáticos que se ejecutan **en tu Mac** con tu toolchain de Swift. De forma opcional, puedes pedir una revisión pedagógica con **Apple Intelligence**, que funciona en el propio dispositivo.

El objetivo no es memorizar soluciones, sino entenderlas.

> La IA aconseja. Los tests determinan el resultado funcional.

> [!NOTE]
> Kontrol Code sigue en desarrollo. La primera versión ya se puede descargar y usar, pero las funcionalidades y los requisitos pueden cambiar antes del lanzamiento definitivo.

## Funcionalidades

- **Catálogo de retos:** 20 retos originales organizados por temática y dificultad.
- **Editor de código:** un espacio integrado para escribir y revisar soluciones en Swift.
- **Ejecución local:** compilación y tests en tu Mac con Swift Package Manager y Swift Testing, sin servidores ni cuentas.
- **Pruebas automatizadas:** resultados por test, errores de compilación con número de línea, casos límite y detección de bucles infinitos.
- **Pistas progresivas:** orientación para avanzar sin revelar nunca la solución completa.
- **Seguimiento del progreso:** registro local de retos completados, intentos y pistas con SwiftData.
- **Mentoría opcional:** revisión con Apple Intelligence (Foundation Models), desactivada por defecto. Otros proveedores (ChatGPT, GitHub Copilot, API propia o IA local) están previstos para fases posteriores, una vez validadas sus condiciones de acceso.
- **Español e inglés (EE. UU.):** interfaz, retos y respuestas del mentor.

El aprendizaje no requiere una cuenta ni depende de un servicio de mentoría externo.

## Descargar

1. Ve a [Releases](https://github.com/kontroldev/Kontrol-Code/releases) y descarga
   `KontrolCode-<versión>-macOS.zip` (binario universal: Apple Silicon e Intel).
2. Descomprímelo y mueve `KontrolCode.app` a la carpeta *Aplicaciones*.
3. La app todavía **no está notarizada por Apple**, así que la primera vez macOS la bloqueará.
   Para abrirla:
   - Intenta abrirla una vez y cierra el aviso.
   - Ve a *Ajustes del Sistema → Privacidad y seguridad* y pulsa **Abrir igualmente**.

Opcionalmente, comprueba que la descarga es íntegra comparando su huella con el archivo
`.sha256` publicado en la release:

```sh
shasum -a 256 KontrolCode-<versión>-macOS.zip
```

Para ejecutar los retos necesitas además un toolchain de Swift 6 o posterior (ver [Requisitos](#requisitos)).

## Idioma

La app usa automáticamente el idioma del sistema: inglés si macOS está en inglés y español en
cualquier otro caso. Para elegir el idioma solo para Kontrol Code, ve a
*Ajustes del Sistema → General → Idioma y región → Aplicaciones*, pulsa **+**, elige
**Kontrol Code** y el idioma, y vuelve a abrir la app.

## Ruta de aprendizaje

El catálogo incluye **20 retos** distribuidos en cuatro bloques:

| Bloque | Contenido | Retos |
| --- | --- | ---: |
| Fundamentos | Tipos, condiciones, bucles, funciones, cadenas y colecciones. | 6 |
| Swift idiomático | Optionals, gestión de errores, enumeraciones, estructuras, protocolos y extensiones. | 6 |
| Swift avanzado | Genéricos, closures, concurrencia, actores, inmutabilidad y transformación de datos. | 6 |
| Testing | Diseño de casos límite y pruebas parametrizadas. | 2 |

Cada reto tiene objetivos claros, nivel de dificultad, pistas graduales, una rúbrica y tests de referencia. Los retos que procedan de proyectos comunitarios conservarán su atribución y las condiciones de sus respectivas licencias.

## Tecnologías

| Tecnología | Propósito |
| --- | --- |
| [Swift](https://www.swift.org/) | Lenguaje principal del proyecto y de los ejercicios. |
| [SwiftUI](https://developer.apple.com/xcode/swiftui/) | Interfaz nativa para macOS. |
| [AppKit](https://developer.apple.com/documentation/appkit) | Editor de código. |
| [SwiftData](https://developer.apple.com/xcode/swiftdata/) | Persistencia local del progreso. |
| [Swift Testing](https://developer.apple.com/xcode/swift-testing/) | Tests de la app y validación de los ejercicios. |
| [Swift Package Manager](https://www.swift.org/documentation/package-manager/) | Compilación y ejecución de cada reto. |
| [Foundation Models](https://developer.apple.com/documentation/foundationmodels) | Mentor opcional con Apple Intelligence en el dispositivo. |
| [XCTest](https://developer.apple.com/documentation/xctest) | Pruebas de interfaz. |
| String Catalogs | Traducción de la app al español y al inglés. |

## Arquitectura

Kontrol Code sigue un enfoque *local-first*, separando la experiencia de usuario, la ejecución del código y los servicios opcionales de mentoría.

```mermaid
flowchart TD
    A["Aplicación macOS"] --> B["Catálogo de retos"]
    A --> C["Editor de código"]
    A --> D["Progreso local"]
    C --> E["Motor de ejecución local"]
    B --> E
    E --> F["Compilación y pruebas (SwiftPM + Swift Testing)"]
    F --> G["Resultados y diagnóstico"]
    G --> A
    A -. "Solicitud voluntaria" .-> H["Mentor opcional (Apple Intelligence)"]
```

```
Untitled Project/
├── App/          Punto de entrada, estado global y navegación
├── Core/         Lógica sin UI: retos, ejecutor, progreso, mentor, Markdown
├── Features/     Pantallas SwiftUI (Inicio, Retos, Laboratorio, Revisión, Progreso, Ajustes)
├── Content/      Retos en formato .challenge (es.lproj/ y en.lproj/)
└── Localizable.xcstrings   Textos de la interfaz en español e inglés
```

## Roadmap

| Hito | Alcance | Estado |
| --- | --- | --- |
| Product Discovery | Visión del producto, análisis de alternativas y riesgos. | Completado |
| Validación técnica y definición | Compilador, ejecución local, pruebas de viabilidad, requisitos y prototipo. | Completado |
| Alpha | Editor, catálogo local, motor de validación, progreso y primeros retos. | Completado |
| Beta | 20 retos, mentor con Apple Intelligence, español e inglés, accesibilidad y control de calidad. | En curso |
| Lanzamiento | Distribución firmada y notarizada, documentación y apertura a la comunidad. | Planificado |

No se ha anunciado una fecha de lanzamiento definitivo.

## Requisitos

| Requisito | Versión |
| --- | --- |
| macOS | 26 o posterior |
| Xcode (para compilar la app) | 26 o posterior |
| Toolchain de Swift (para ejecutar los retos) | 6.0 o posterior (Xcode, Command Line Tools o swiftly) |
| Apple Intelligence (opcional) | Mac compatible con Apple Intelligence activado |

La app busca `swift` con `xcrun --find swift` y, si no lo encuentra, en `~/.swiftly/bin/swift`.

## Compilar y ejecutar

```bash
git clone https://github.com/kontroldev/kontrol-code.git
cd kontrol-code
```

1. Abre `Untitled Project.xcodeproj` en Xcode.
2. En *Signing & Capabilities* elige tu propio equipo de desarrollo (o "Sign to Run Locally").
3. Ejecuta el esquema **Untitled Project** (⌘R).

La primera ejecución de un reto tarda más porque SwiftPM compila el paquete; las siguientes
reutilizan la compilación incremental.

## Testing y calidad

```sh
xcodebuild test -project "Untitled Project.xcodeproj" -scheme "Untitled Project" -destination "platform=macOS"
```

- `KontrolCodeTests` (Swift Testing): núcleo, parser de retos, catálogo, ejecutor, progreso y mentor.
  Las pruebas con la etiqueta `integration` compilan y ejecutan **cada reto real** con el toolchain
  local: la solución de referencia debe pasar y la plantilla inicial debe fallar.
- `KontrolCodeUITests` (XCUITest): recorrido principal con servicios simulados (`-uiTesting`).
  Se lanzan con la app en español, porque comprueban textos de la interfaz.

La estrategia de calidad se basa en estos principios:

- Verificar el comportamiento esperado a partir de los requisitos, incluidos casos normales, errores y casos límite.
- Escribir pruebas independientes, deterministas y reproducibles.
- Corregir la implementación cuando una prueba válida detecte un defecto, sin debilitar las comprobaciones para obtener un resultado satisfactorio.
- Evitar regresiones y documentar los casos que todavía no estén cubiertos.

## Empaquetar una versión

```sh
xcodebuild archive -project "Untitled Project.xcodeproj" -scheme "Untitled Project" \
  -configuration Release -destination "generic/platform=macOS" \
  -archivePath build/KontrolCode.xcarchive
ditto -c -k --sequesterRsrc --keepParent \
  build/KontrolCode.xcarchive/Products/Applications/KontrolCode.app dist/KontrolCode-<versión>-macOS.zip
shasum -a 256 dist/KontrolCode-<versión>-macOS.zip > dist/KontrolCode-<versión>-macOS.zip.sha256
```

Adjunta el `.zip` y el `.sha256` a una release de GitHub. Las carpetas `build/` y `dist/` están
en `.gitignore`. Para distribuir sin el aviso de Gatekeeper hace falta firmar con un certificado
*Developer ID* y notarizar la app.

## Traducciones

- Textos de la interfaz: `Untitled Project/Localizable.xcstrings` (idioma base: español).
- Retos: una copia por idioma en `Untitled Project/Content/Challenges/es.lproj/` y `en.lproj/`.
  Cada reto debe tener el mismo `id` en todos los idiomas para que el progreso se conserve.
- Mentor: responde en el idioma con el que se muestra la app.

## Privacidad y seguridad

El progreso se guarda en tu Mac y no hay ningún backend obligatorio.

El código de los retos se ejecuta localmente con límites de tiempo, un entorno de variables mínimo y procesos que se cierran al agotar el tiempo. **Todavía no hay aislamiento de red ni de sistema de archivos**: el código se ejecuta con tus permisos de usuario, igual que en Xcode o en un Playground. Un aislamiento completo queda como trabajo futuro. Los detalles están en el [modelo de seguridad del ejecutor](docs/SECURITY.md).

El mentor es opcional y está desactivado por defecto. Solo recibe el enunciado, tu código y los resultados de los tests, y únicamente cuando pides una revisión. Con Apple Intelligence, todo se procesa en tu Mac.

- [Privacidad](PRIVACY.md)
- [Modelo de seguridad del ejecutor](docs/SECURITY.md)

## Contribuciones

Kontrol Code se plantea como un proyecto gratuito y de código abierto. Las contribuciones pueden incluir:

- Nuevos retos de programación y casos de prueba.
- Mejoras de accesibilidad y experiencia de usuario.
- Correcciones de errores y mejoras de rendimiento.
- Documentación y traducciones.

Consulta [cómo contribuir y el formato de los retos](CONTRIBUTING.md).

## Licencia

La licencia del proyecto se decidirá antes de su publicación como código abierto. Los retos incluidos declaran licencia MIT en sus metadatos. Los componentes y materiales de terceros mantendrán sus propias condiciones y avisos de licencia.

## Autor

**Raúl Gallego** · Kontrol App Studio

Desarrollo de aplicaciones nativas para el ecosistema Apple.

[GitHub — @kontroldev](https://github.com/kontroldev)

---

<div align="center">

**Kontrol App Studio**

Aprender. Crear. Evolucionar.

</div>
