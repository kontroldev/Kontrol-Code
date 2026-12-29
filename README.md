<div align="center">

<img width="2172" height="724" alt="Kontrol Code — Aprende Swift, supera retos" src="https://github.com/user-attachments/assets/67756bde-9e92-4f6f-823f-a68431cd97e6" />

**Aprende Swift. Practica. Mejora con cada reto.**

Una aplicación educativa nativa para macOS, creada para ayudar a la comunidad a aprender Swift a través de la práctica.

![Platform](https://img.shields.io/badge/Platform-macOS%2026%2B-000000?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-6-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-007AFF?logo=swift&logoColor=white)
![SwiftData](https://img.shields.io/badge/SwiftData-0057D9?logo=swift&logoColor=white)
![Swift Testing](https://img.shields.io/badge/Swift%20Testing-34C759?logo=swift&logoColor=white)
![Status](https://img.shields.io/badge/Estado-Alpha-orange)
[![Código](https://img.shields.io/badge/C%C3%B3digo-MIT-blue)](LICENSE)
[![Contenido](https://img.shields.io/badge/Contenido-Derechos%20reservados-orange)](CONTENT-LICENSE.md)
[![Contribuciones](https://img.shields.io/badge/Contribuciones-Bienvenidas-brightgreen)](CONTRIBUTING.md)

Un proyecto de [Kontrol App Studio](https://github.com/kontroldev).

[Características](#características) · [Primeros pasos](#primeros-pasos) · [Tecnologías](#tecnologías) · [Cómo contribuir](#cómo-contribuir) · [Licencia](#licencia)

</div>

---

## Sobre el proyecto

Kontrol Code nace de mi propia experiencia aprendiendo Swift y de la convicción de que la mejor manera de aprender a programar es escribir código, experimentar, equivocarse y comprender por qué una solución funciona.

El objetivo es ofrecer a la comunidad un entorno de aprendizaje gratuito, accesible y estructurado, desde los fundamentos del lenguaje hasta conceptos más avanzados como la concurrencia y las pruebas automatizadas.

**El objetivo no es memorizar soluciones, sino entenderlas.**

Kontrol Code es un proyecto educativo y colaborativo. Su código fuente se publica bajo la licencia MIT, mientras que el contenido educativo mantiene todos los derechos reservados (consulta [Licencia](#licencia)). Está pensado tanto para quienes empiezan a programar como para desarrolladores que quieran reforzar sus conocimientos de Swift.

> [!NOTE]
> El proyecto se encuentra en fase alpha. El código fuente es público y las contribuciones son bienvenidas, pero todavía se están validando la seguridad, la calidad y los derechos de distribución del catálogo. No es una versión final ni se anuncia una fecha de lanzamiento.

## Características

La implementación actual incluye:

- **20 retos de programación:** distribuidos por temática y dificultad.
- **Editor de código integrado:** escribe y revisa tus soluciones en Swift directamente desde la aplicación.
- **Ejecución local:** utiliza la toolchain de Swift instalada en el Mac para compilar y validar los ejercicios.
- **Pruebas automatizadas:** comprueba el comportamiento de tus soluciones, identifica errores y revisa los resultados mediante Swift Testing.
- **Pistas progresivas:** recibe orientación sin descubrir directamente la solución.
- **Seguimiento del progreso:** guarda localmente tu código, tus intentos y los retos completados con SwiftData.
- **Mentor opcional con Apple Intelligence:** recibe sugerencias y preguntas para reflexionar mediante Foundation Models, en Macs compatibles.
- **Español e inglés:** catálogo disponible en ambos idiomas.
- **Sin cuentas ni servidor obligatorio:** el aprendizaje básico no depende de una conexión a servicios externos.

## Ruta de aprendizaje

El catálogo actual contiene 20 retos, organizados en cuatro bloques:

| Bloque | Contenido | Retos |
| --- | --- | ---: |
| Fundamentos | Tipos, condiciones, bucles, funciones, cadenas y colecciones. | 6 |
| Swift intermedio | Optionals, errores, enums, structs, protocolos y extensiones. | 6 |
| Swift avanzado | Genéricos, closures, async/await, actores, inmutabilidad y transformación de datos. | 6 |
| Testing | Diseño de casos límite y pruebas parametrizadas. | 2 |
| **Total** | | **20** |

Cada reto incluye un enunciado, objetivos, código inicial, pistas, criterios de evaluación, pruebas y una solución de referencia para validar el ejercicio.

> [!IMPORTANT]
> La procedencia y las licencias de los retos existentes están pendientes de revisión. Consulta el [registro de procedencia](docs/CHALLENGE_SOURCES.md). La disponibilidad pública del repositorio no implica que todos los materiales estén autorizados para su redistribución.

## Primeros pasos

### Requisitos

- Un Mac con macOS 26 o posterior, según la configuración actual del target de la aplicación.
- Xcode con soporte para las APIs del proyecto y Swift 6. Se ha identificado Xcode 27.3 en el entorno de desarrollo; la versión mínima de Xcode aún no se ha validado.
- Git.
- Una toolchain de Swift 6.0 o posterior para ejecutar los retos.
- Apple Intelligence es opcional: el mentor requiere un Mac compatible, Apple Intelligence activado y el modelo disponible en el dispositivo.

### Clonar y abrir el proyecto

```bash
git clone https://github.com/kontroldev/kontrol-code.git
cd kontrol-code
```

Abre el proyecto en Xcode:

```bash
open kontrol-code.xcodeproj
```

En Xcode:

1. Selecciona el esquema **kontrol-code** y el destino **My Mac**.
2. Si Xcode solicita configurar la firma, utiliza tu propio equipo de desarrollo o una configuración de firma local compatible. No necesitas el equipo de firma de Kontrol App Studio.
3. Pulsa **⌘R** para compilar y ejecutar.
4. Si el ejecutor no localiza Swift, comprueba la instalación de Xcode y de la toolchain.

La alpha ejecuta código local sin aislamiento completo. Utiliza únicamente código y retos en cuya procedencia confíes; consulta primero el [modelo de seguridad](docs/SECURITY.md).

## Tecnologías

Kontrol Code apuesta por el ecosistema nativo de Apple, sin dependencias externas de terceros en el proyecto Xcode actual.

| Tecnología | Propósito |
| --- | --- |
| [Swift](https://www.swift.org/) | Lenguaje principal de la aplicación y los ejercicios. |
| [SwiftUI](https://developer.apple.com/xcode/swiftui/) | Interfaz nativa para macOS. |
| [AppKit](https://developer.apple.com/documentation/appkit) | Editor de código e integración con el sistema. |
| [SwiftData](https://developer.apple.com/xcode/swiftdata/) | Persistencia local del código y el progreso. |
| [Foundation Models](https://developer.apple.com/documentation/foundationmodels) | Mentor educativo con el modelo de Apple Intelligence en el dispositivo. |
| [Swift Testing](https://developer.apple.com/xcode/swift-testing/) | Pruebas unitarias, del catálogo y de las soluciones. |
| [Swift Package Manager](https://www.swift.org/documentation/package-manager/) | Creación y ejecución de los paquetes temporales de validación. |
| [XCTest](https://developer.apple.com/documentation/xctest) | Pruebas de interfaz de usuario. |

## Arquitectura

La aplicación sigue un enfoque *local-first*, separando la interfaz, el catálogo, la persistencia, la ejecución de los retos y la mentoría.

```mermaid
flowchart TD
    A["Kontrol Code · macOS"] --> B["Catálogo de retos"]
    A --> C["Editor de código"]
    A --> D["Progreso local · SwiftData"]
    B --> E["Motor de ejecución local"]
    C --> E
    E --> F["Swift Package Manager + Swift Testing"]
    F --> G["Resultados y diagnóstico"]
    G --> A
    G -. "Mentor opcional" .-> H["Apple Intelligence · Foundation Models"]
```

### Estructura del proyecto

```text
kontrol-code.xcodeproj/   # Proyecto de Xcode
kontrol-code/             # Código de la aplicación
├── App/                  # Punto de entrada, estado y navegación
├── Assets.xcassets/      # Icono, logotipo y colores
├── Content/
│   └── Challenges/       # Retos (es.lproj y en.lproj)
├── Core/
│   ├── Challenges/       # Catálogo y validación de retos
│   ├── Markdown/         # Procesamiento de contenido
│   ├── Mentor/           # Mentor educativo
│   ├── Progress/         # Persistencia y reglas de progreso
│   └── Runner/           # Compilación y ejecución local
├── Features/             # Pantallas y componentes
└── Localizable.xcstrings # Textos de la interfaz en español e inglés

KontrolCodeTests/         # Pruebas unitarias y de integración
KontrolCodeUITests/       # Pruebas de interfaz
Recursos/                 # Imágenes del proyecto
docs/                     # Documentación de seguridad y procedencia
.github/                  # Normas de colaboración en GitHub
```

## Testing y calidad

El proyecto ya incluye suites con Swift Testing y pruebas de interfaz con XCTest. La validación abarca el catálogo, el parser de retos, la ejecución de soluciones, los diagnósticos del compilador, el progreso y el mentor.

Para ejecutar las pruebas desde Xcode, selecciona el esquema **kontrol-code** y pulsa **⌘U**.

Si prefieres utilizar Terminal:

```bash
xcodebuild -project kontrol-code.xcodeproj \
  -scheme "kontrol-code" \
  -destination 'platform=macOS' \
  test
```

Si tienes varias instalaciones de Xcode, asegúrate de seleccionar la correcta. Los comandos presuponen que la firma, la toolchain y el entorno de Xcode están configurados. La ejecución completa de la suite y sus resultados deberán verificarse antes de cada release.

Las pruebas de integración comprueban que la solución de referencia supera los tests y que el código inicial no los supera todavía. No reduzcas o elimines comprobaciones válidas para conseguir resultados satisfactorios.

## Privacidad y seguridad

- El código y el progreso del alumno se almacenan localmente con SwiftData.
- No se requiere cuenta ni se ha implementado un servidor propio ni analíticas.
- El mentor de Apple Intelligence está desactivado por defecto y utiliza el modelo del dispositivo cuando está disponible.
- El motor de ejecución aplica límites de tiempo y utiliza un entorno reducido para los procesos de compilación y pruebas.

> [!WARNING]
> La alpha no utiliza App Sandbox. El código ejecutado puede acceder a la red y a archivos según los permisos del usuario. Los límites de tiempo y el Hardened Runtime no constituyen un aislamiento de seguridad. No ejecutes código desconocido ni distribuyas una release sin revisar estas limitaciones.

Más información: [PRIVACY.md](PRIVACY.md) · [Modelo de seguridad](docs/SECURITY.md).

Si descubres una vulnerabilidad, comunícala de forma privada mediante un aviso de seguridad de GitHub, si está habilitado, o contacta con el mantenedor. No publiques detalles sensibles en un issue.

## Roadmap

| Hito | Alcance | Estado |
| --- | --- | --- |
| Base de la aplicación | App nativa, editor, catálogo, ejecución y progreso. | Implementado |
| Ruta de aprendizaje | 20 retos en español e inglés. | Implementado; procedencia pendiente de revisión |
| Mentor educativo | Integración opcional con Foundation Models. | Implementado |
| Calidad y seguridad | Validación de pruebas, accesibilidad y aislamiento de ejecución. | En curso |
| Crecimiento de la comunidad | Nuevos retos, documentación y mejoras de los colaboradores. | Abierto a propuestas |

## Cómo contribuir

**Kontrol Code también es un proyecto para aprender colaborando.**

No necesitas ser un desarrollador experto para aportar algo útil. Si estás aprendiendo Swift, tu experiencia puede ayudar a otras personas que están empezando.

### ¿Qué puedes aportar?

- Nuevos retos de programación originales o con una licencia compatible y debidamente documentada.
- Correcciones y mejoras de los retos existentes.
- Casos de prueba adicionales.
- Correcciones de errores y mejoras de rendimiento.
- Mejoras de accesibilidad y de la interfaz.
- Traducciones al español o al inglés.
- Documentación, ejemplos y sugerencias de funcionalidades.

### Enviar una propuesta

1. Si vas a realizar un cambio importante, abre primero un [issue](https://github.com/kontroldev/kontrol-code/issues) para explicar tu propuesta.
2. Haz un **fork** desde la página principal del repositorio.
3. Clona tu fork y crea una rama para trabajar en tu aportación:

```bash
git clone https://github.com/TU-USUARIO/kontrol-code.git
cd kontrol-code
git switch -c feature/mi-mejora
```

4. Realiza los cambios, ejecuta las pruebas correspondientes y revisa que no haya información privada ni contenidos de terceros sin autorización.
5. Prepara y sube tus cambios:

```bash
git add .
git commit -m "Describe la mejora"
git push -u origin feature/mi-mejora
```

6. Desde tu fork en GitHub, abre una **Pull Request** hacia la rama `main` de `kontroldev/kontrol-code`. Explica qué has cambiado, por qué y qué pruebas has realizado.
7. Espera la revisión del mantenedor y atiende cualquier comentario.

Todas las propuestas se revisarán antes de incorporarlas al repositorio oficial. La decisión final de aceptar o rechazar una Pull Request corresponde a **Raúl Gallego (@kontroldev)**, mantenedor del proyecto. No se integran automáticamente.

### Añadir un reto de Swift

Los retos se almacenan en archivos `.challenge` dentro de `kontrol-code/Content/Challenges/`:

- `es.lproj/`: versión en español.
- `en.lproj/`: versión en inglés.

Cada reto incluye metadatos, un enunciado, código inicial, pruebas y una solución de referencia. Los identificadores y nombres de archivo deben coincidir entre idiomas.

Consulta [CONTRIBUTING.md](CONTRIBUTING.md) para conocer el formato completo, las normas de autoría y las pruebas requeridas antes de enviar una propuesta. Al crear material nuevo, utiliza únicamente contenido sobre el que poseas los derechos necesarios y documenta cualquier fuente externa en [CHALLENGE_SOURCES.md](docs/CHALLENGE_SOURCES.md).

## Licencia

Kontrol Code utiliza dos licencias distintas:

| Estado | Qué incluye | Condiciones |
| --- | --- | --- |
| 🟢 **Código abierto — [MIT License](LICENSE)** | Todos los archivos `.swift` de la aplicación y de las pruebas, y la configuración del proyecto de Xcode. | Pueden utilizarse, modificarse, redistribuirse e incluso comercializarse, respetando los avisos de autoría. |
| 🟠 **Derechos reservados — [Contenido educativo](CONTENT-LICENSE.md)** | Los retos (`.challenge`: enunciados, pistas, código inicial, pruebas, soluciones y traducciones), los textos de la interfaz (`.xcstrings`), las imágenes, el icono, los logotipos, los archivos JSON y demás recursos, tutoriales y vídeos. | Están excluidos de la licencia MIT y no pueden redistribuirse bajo ella. |

### Por qué dos licencias

He tomado esta decisión para fomentar el aprendizaje y la colaboración, pero evitar que otras personas copien íntegramente la aplicación y la publiquen en la App Store.

El código es la parte que más ayuda a quien está aprendiendo: puedes estudiarlo, reutilizar sus ideas y soluciones técnicas en tus propios proyectos y proponer mejoras. El contenido educativo es el trabajo que da identidad a Kontrol Code, por lo que se reserva para que no pueda publicarse una copia de la aplicación con sus retos, sus textos y su imagen.

| Puedes | No puedes, sin autorización por escrito |
| --- | --- |
| Estudiar, modificar y reutilizar el código `.swift`, incluso en proyectos comerciales, conservando el aviso de copyright. | Copiar o redistribuir los retos, los textos, las imágenes o el resto del contenido educativo. |
| Clonar el repositorio y ejecutar la aplicación en tu Mac para aprender. | Publicar en la App Store, o en cualquier otra tienda, una aplicación que incluya el contenido de Kontrol Code. |
| Proponer mejoras de código y de contenido mediante Pull Requests. | Usar el nombre, el logotipo o la identidad visual de Kontrol Code o Kontrol App Studio en un producto derivado o insinuar que es oficial. |

Este resumen no sustituye a los textos completos de [LICENSE](LICENSE), [CONTENT-LICENSE.md](CONTENT-LICENSE.md) y [NOTICE](NOTICE).

Los materiales de terceros conservan sus licencias aplicables y la procedencia de los retos existentes sigue en revisión ([registro de procedencia](docs/CHALLENGE_SOURCES.md)). Tampoco se revocan los derechos concedidos válidamente con anterioridad.

## Autor

**Raúl Gallego** · Kontrol App Studio

Desarrollo de aplicaciones nativas para el ecosistema Apple.

[GitHub — @kontroldev](https://github.com/kontroldev)

Si Kontrol Code te ayuda a aprender Swift, compartir tu experiencia, comunicar un error, proponer un reto o darle una estrella al repositorio son buenas maneras de apoyar el proyecto.

---

<div align="center">

**Kontrol App Studio**

Aprender. Crear. Evolucionar.

</div>
