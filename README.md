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
[![Contenido propio](https://img.shields.io/badge/Contenido%20propio-Derechos%20reservados-orange)](LICENSE-CONTENT.md)
[![Contribuciones](https://img.shields.io/badge/Contribuciones-Bienvenidas-brightgreen)](CONTRIBUTING.md)

Un proyecto de [Kontrol App Studio](https://github.com/kontroldev).

[Características](#características) · [Primeros pasos](#primeros-pasos) · [Mentor con IA](#mentor-con-ia) · [Tecnologías](#tecnologías) · [Cómo contribuir](#cómo-contribuir) · [Licencia](#licencia)

</div>

---

## Sobre el proyecto

Kontrol Code nace de mi propia experiencia aprendiendo Swift y de la convicción de que la mejor manera de aprender a programar es escribir código, experimentar, equivocarse y comprender por qué una solución funciona.

El objetivo es ofrecer a la comunidad un entorno de aprendizaje gratuito, accesible y estructurado, desde los fundamentos del lenguaje hasta conceptos más avanzados como la concurrencia y las pruebas automatizadas.

**El objetivo no es memorizar soluciones, sino entenderlas.**

Kontrol Code es un proyecto educativo y colaborativo cuyo código fuente propio es de código abierto bajo la licencia MIT. El contenido educativo y la identidad visual tienen condiciones independientes. Está pensado tanto para quienes empiezan a programar como para desarrolladores que quieran reforzar sus conocimientos de Swift.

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
- **Mentor opcional con Apple Intelligence:** recibe sugerencias y preguntas para reflexionar mediante Foundation Models, en Macs compatibles, sin que tu código salga del dispositivo.
- **Mentores externos opcionales:** ChatGPT (OpenAI), Claude (Anthropic) o GitHub Models, usando tu propia clave de API o token. Las claves se guardan en el Llavero de macOS. Consulta [Mentor con IA](#mentor-con-ia).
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
- Los mentores externos también son opcionales: necesitan conexión a Internet y una clave de API de OpenAI o Anthropic, o un token personal de GitHub con el permiso `Models: read`.

### Instalar la app desde una release

Cuando exista una release cuya distribución esté autorizada y validada, podrá descargarse desde la página de [releases](https://github.com/kontroldev/kontrol-code/releases):

1. Descarga el archivo `KontrolCode-<versión>-macOS.zip` y verifica su integridad con el archivo `.sha256` correspondiente:

   ```bash
   shasum -a 256 -c KontrolCode-<versión>-macOS.zip.sha256
   ```

2. Descomprime el zip y mueve `KontrolCode.app` a la carpeta **Aplicaciones**.
3. Instala Xcode o las Command Line Tools (`xcode-select --install`). Sin una toolchain de Swift la app no puede compilar ni ejecutar los retos.

> [!IMPORTANT]
> La alpha no está firmada con Developer ID ni notarizada por Apple. Si macOS no permite abrir una copia, utiliza el proyecto de Xcode mientras se completa la validación. La existencia de una release no sustituye la auditoría de procedencia del catálogo ni confirma su autorización para redistribuirse.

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

## Mentor con IA

El mentor es **opcional y está desactivado por defecto**. Los tests y el progreso funcionan siempre sin IA: el mentor aconseja, pero el resultado funcional lo deciden los tests.

Desde **Ajustes → Elige tu mentor** puedes activar uno de estos proveedores (solo uno a la vez):

| Proveedor | Dónde se ejecuta | Qué necesitas | Modelo por defecto |
| --- | --- | --- | --- |
| Apple Intelligence | En tu Mac | Un Mac compatible con Apple Intelligence activado | Modelo del sistema |
| ChatGPT (OpenAI) | API de OpenAI | [Clave de API de OpenAI](https://platform.openai.com/api-keys) | `gpt-5` |
| Claude (Anthropic) | API de Anthropic | [Clave de API de Anthropic](https://platform.claude.com/settings/keys) | `claude-opus-5-5` |
| GitHub Models | API de GitHub Models | Tu cuenta de GitHub (**Iniciar sesión con GitHub**) o un [token personal](https://github.com/settings/personal-access-tokens/new) con el permiso `Models: read` | `openai/gpt-4.1` |

- **Tus claves, tu cuenta:** la app no incluye claves propias ni pasa por ningún servidor intermedio. Las peticiones van directamente desde tu Mac al proveedor y el uso se factura en tu cuenta. Las claves de API de OpenAI y Anthropic son distintas de las suscripciones a ChatGPT y Claude.
- **Iniciar sesión con GitHub:** la app muestra un código, lo introduces en github.com y GitHub autoriza a Kontrol Code solo con el permiso de lectura de modelos (`Models: read`). No se usa contraseña ni servidor propio. Al cerrar sesión se borra el token del Mac; para revocarlo también en GitHub, usa [Applications → Authorized GitHub Apps](https://github.com/settings/apps/authorizations).
- **Llavero de macOS:** las claves se guardan en el Llavero, nunca en preferencias ni en ficheros, y puedes borrarlas desde Ajustes.
- **Mismos datos para todos:** a cualquier proveedor se le envían solo el enunciado, tu código (recortado a 6000 caracteres), el resumen de los tests y la rúbrica, sin rutas personales, y únicamente cuando abres la revisión.
- **Modelo configurable:** puedes cambiar el modelo de cada proveedor externo en Ajustes.
- **GitHub Copilot:** Copilot no ofrece una API pública de chat para apps de terceros. Por eso la integración usa GitHub Models, la API oficial de modelos de GitHub, accesible con tu cuenta de GitHub.

Consulta la [política de privacidad](PRIVACY.md) para más detalles.

### Elegir el modelo

Cada proveedor externo tiene un campo **Modelo** en su tarjeta de Ajustes. El texto se envía tal cual a la API, sin validarlo: si no existe, la revisión falla con un error HTTP. Si lo dejas vacío se usa el modelo por defecto de la tabla anterior. En GitHub Models el identificador tiene la forma `publicador/modelo` (por ejemplo `openai/gpt-4.1-mini` o `meta/llama-3.3-70b-instruct`); la lista vigente está en el [catálogo de GitHub Models](https://github.com/marketplace/models).

### Añadir otro proveedor de IA

Cualquier servicio con una API de chat compatible con OpenAI (`/chat/completions`) o con la de Anthropic (`/v1/messages`) se añade sin tocar el resto de la app. Los pasos son:

1. **Nuevo caso en `MentorProviderKind`** (`Core/Mentor/MentorProviderKind.swift`). Añade el `case` y completa todos los `switch` del fichero: `displayName`, `vendorName`, `remoteAPI`, `endpoint`, `defaultModel` y `credentialHelpURL`. El compilador señala los que falten. Para una API compatible con OpenAI usa `.chatCompletions`; para una como la de Anthropic, `.anthropicMessages`.
2. **Cabeceras especiales (opcional).** Si el proveedor las exige, añádelas en `RemoteMentor.makeURLRequest` (`Core/Mentor/RemoteMentor.swift`), como ya se hace con `X-GitHub-Api-Version` para GitHub Models. La autenticación por defecto es `Authorization: Bearer <clave>` en `.chatCompletions` y `x-api-key` en `.anthropicMessages`.
3. **Tarjeta de Ajustes.** En `Features/Settings/RemoteMentorCard.swift` añade el icono (`symbol`) y la descripción (`detail`). La tarjeta aparece sola en **Ajustes → Elige tu mentor** porque `SettingsView` recorre `MentorProviderKind.allCases`.
4. **Textos.** Añade las cadenas nuevas a `Localizable.xcstrings` en español e inglés.
5. **Tests.** Añade un caso en `KontrolCodeTests/Mentor/RemoteMentorTests.swift` que compruebe la URL, las cabeceras y el cuerpo de la petición. Los tests usan `HTTPTransport` y `InMemoryCredentialStore`, así que no necesitan red ni Llavero.
6. **Documentación.** Añade el proveedor a la tabla de arriba y a [PRIVACY.md](PRIVACY.md), porque esos datos salen del Mac hacia un tercero.

La clave se guarda en el Llavero con el nombre del caso (`rawValue`) como cuenta, sin cambios adicionales. Un login propio (como el de GitHub) es opcional y requiere un controlador aparte, siguiendo `GitHubLoginController`.

Si el servicio no ofrece ninguna de esas dos APIs, hay que añadir un nuevo valor a `RemoteAPI` y su rama en `makeURLRequest` y en `parseReview`.

## Tecnologías

Kontrol Code apuesta por el ecosistema nativo de Apple, sin dependencias externas de terceros en el proyecto Xcode actual.

| Tecnología | Propósito |
| --- | --- |
| [Swift](https://www.swift.org/) | Lenguaje principal de la aplicación y los ejercicios. |
| [SwiftUI](https://developer.apple.com/xcode/swiftui/) | Interfaz nativa para macOS. |
| [AppKit](https://developer.apple.com/documentation/appkit) | Editor de código e integración con el sistema. |
| [SwiftData](https://developer.apple.com/xcode/swiftdata/) | Persistencia local del código y el progreso. |
| [Foundation Models](https://developer.apple.com/documentation/foundationmodels) | Mentor educativo con el modelo de Apple Intelligence en el dispositivo. |
| [URLSession](https://developer.apple.com/documentation/foundation/urlsession) | Conexión con los mentores externos (OpenAI, Anthropic y GitHub Models), sin SDK de terceros. |
| [Keychain Services](https://developer.apple.com/documentation/security/keychain-services) | Almacenamiento seguro de las claves de API de los mentores externos. |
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
    G -. "Mentor opcional (tu clave)" .-> I["OpenAI · Anthropic · GitHub Models"]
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
│   ├── Mentor/           # Mentor educativo (Apple Intelligence y proveedores externos)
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

Kontrol Code distingue dos ámbitos de derechos:

| Ámbito | Licencia y permisos |
| --- | --- |
| [Código fuente — MIT](LICENSE) | El código Swift propio de la aplicación y la configuración del proyecto Xcode pueden estudiarse, utilizarse, modificarse, redistribuirse e incluso comercializarse, respetando los avisos de autoría y las condiciones de la licencia. |
| [Contenido educativo e identidad visual — Derechos reservados](LICENSE-CONTENT.md) | Los derechos sobre el contenido original y los recursos de titularidad de Kontrol App Studio se reservan. Los retos, enunciados, pistas, soluciones, pruebas del catálogo, imágenes, textos, iconos, logotipos y otros materiales no se licencian automáticamente bajo MIT. Los contenidos de terceros o colaboradores conservan sus licencias y permisos aplicables. |

### ¿Por qué he elegido este modelo?

He tomado esta decisión para fomentar el aprendizaje, el intercambio de conocimientos y la colaboración dentro de la comunidad Swift. Quiero que cualquier persona pueda estudiar el código de Kontrol Code, aprender de su arquitectura, aportar mejoras y utilizar lo aprendido en sus propios proyectos.

Al mismo tiempo, quiero proteger el trabajo creativo que hay detrás de la aplicación y evitar que otras personas copien íntegramente sus contenidos y su identidad para publicar una versión prácticamente idéntica en la App Store sin autorización.

La diferencia es importante: **puedes reutilizar el código MIT, incluso en proyectos comerciales, pero esa licencia no concede permisos sobre el contenido educativo ni la identidad visual.** Es una forma de compartir el conocimiento sin renunciar a los derechos sobre los materiales originales.

Las contribuciones al proyecto son bienvenidas mediante Pull Requests, con revisión del mantenedor y respeto a los derechos de cada autor. Consulta [CONTRIBUTING.md](CONTRIBUTING.md) y [NOTICE](NOTICE).

> [!IMPORTANT]
> La procedencia y licencias de los 20 retos actuales siguen pendientes de revisión. No se presume que sean propiedad de Kontrol App Studio ni que se puedan redistribuir bajo MIT. No debe redistribuirse el catálogo ni la alpha que lo incluye hasta verificar los permisos. Los materiales de terceros conservan sus licencias; no se revocan derechos concedidos válidamente con anterioridad. Consulta [CHALLENGE_SOURCES.md](docs/CHALLENGE_SOURCES.md).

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
