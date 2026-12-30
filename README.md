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
- **Mentor opcional con un modelo local:** usa un modelo descargado con LM Studio u Ollama, gratis y sin cuenta. Consulta [Mentor con IA](#mentor-con-ia).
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
- El mentor con modelo local también es opcional: necesita [LM Studio](https://lmstudio.ai) u [Ollama](https://ollama.com) con un modelo descargado.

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

Los dos mentores son **gratuitos y se ejecutan en tu Mac**: Kontrol Code es una herramienta de aprendizaje y no debe obligar a pagar una API ni a crear una cuenta para completar la formación. Desde **Ajustes → Elige tu mentor** puedes activar uno de ellos (solo uno a la vez):

| Mentor | Dónde se ejecuta | Qué necesitas |
| --- | --- | --- |
| Apple Intelligence | En tu Mac, con Foundation Models | Un Mac compatible con Apple Intelligence activado |
| Modelo local | En tu Mac, con [LM Studio](https://lmstudio.ai) u [Ollama](https://ollama.com) | Un Mac con Apple Silicon, la app abierta con su servidor iniciado y un modelo descargado |

- **Sin cuentas ni claves:** ninguno de los dos necesita registrarse ni guardar claves de API.
- **Mismos datos para los dos:** solo se usan el enunciado, tu código (recortado a 6000 caracteres), el resumen de los tests y la rúbrica, sin rutas personales, y únicamente cuando abres la revisión.
- **Tu código no sale del Mac:** con el modelo local, siempre que el servidor sea `localhost`. Si en **Servidor** escribes la dirección de otra máquina, los datos viajan a ella por la red sin cifrar.

Consulta la [política de privacidad](PRIVACY.md) para más detalles.

### Usar un modelo local (LM Studio u Ollama)

Kontrol Code se conecta a la API compatible con OpenAI (`/chat/completions`) que ofrecen LM Studio y Ollama; no hace falta MCP ni ningún complemento.

**Con LM Studio:**

1. Instala [LM Studio](https://lmstudio.ai) y descarga un modelo. Para revisar código Swift funcionan bien los modelos de código de 7B a 14B parámetros (por ejemplo, de la familia Qwen Coder), según la memoria de tu Mac.
2. En la pestaña **Developer**, carga el modelo y pulsa **Start Server**.
3. En Kontrol Code, ve a **Ajustes → Modelo local**. El servidor por defecto es `http://localhost:1234/v1`.
4. Pulsa **Detectar modelos**, elige el modelo y activa **Usar como mentor**.

**Con Ollama:**

1. Instala [Ollama](https://ollama.com) y descarga un modelo (`ollama pull <modelo>`).
2. En **Ajustes → Modelo local**, cambia el servidor a `http://localhost:11434/v1`, pulsa **Detectar modelos** y elige el modelo.

Cualquier otro servidor con una API compatible con OpenAI también funciona: basta con escribir su dirección en **Servidor**.

**Consejos y problemas habituales:**

- Usa `localhost` en la dirección y no `127.0.0.1`: macOS bloquea las conexiones HTTP a direcciones IP sin una excepción de App Transport Security.
- La primera revisión puede tardar más mientras el modelo se carga en memoria; la app espera hasta 5 minutos.
- Si la revisión falla con «no tiene el formato esperado», el modelo no ha respetado el formato de respuesta: prueba con un modelo más grande.
- Si falla con «No se pudo conectar con el servidor local», comprueba que LM Studio u Ollama está abierto y con el servidor iniciado.
- Para ver el diagnóstico del mentor (nunca incluye tu código ni la respuesta del modelo), ejecuta en Terminal:

  ```bash
  /usr/bin/log stream --level debug --predicate 'subsystem == "com.kontroldev.KontrolCode"'
  ```

  Usa la ruta completa: en zsh, `log` a secas es un comando interno distinto.

### Mentores retirados

Las versiones anteriores ofrecían otros mentores que ya no están disponibles:

- **ChatGPT (OpenAI) y Claude (Anthropic):** se retiraron porque obligaban a pagar su API, que se factura aparte de las suscripciones a ChatGPT y Claude.
- **GitHub Models:** GitHub [cerró el servicio el 30 de julio de 2026](https://github.blog/changelog/2026-07-30-github-models-is-now-retired/). Copilot no ofrece una API que puedan usar apps de terceros.

Al actualizar, la app borra del Llavero las claves y tokens que guardaban esos mentores y, si uno de ellos estaba activo, desactiva el mentor para que elijas otro en Ajustes.

Si propones un mentor nuevo, debe ser gratuito para el alumno y respetar los mismos datos mínimos. El código está en `Core/Mentor/` (`MentorProvider`, `LocalModelMentor`) y su tarjeta de Ajustes en `Features/Settings/`. Los tests de `KontrolCodeTests/Mentor/` usan `HTTPTransport` para simular el servidor, así que no necesitan red.

## Tecnologías

Kontrol Code apuesta por el ecosistema nativo de Apple, sin dependencias externas de terceros en el proyecto Xcode actual.

| Tecnología | Propósito |
| --- | --- |
| [Swift](https://www.swift.org/) | Lenguaje principal de la aplicación y los ejercicios. |
| [SwiftUI](https://developer.apple.com/xcode/swiftui/) | Interfaz nativa para macOS. |
| [AppKit](https://developer.apple.com/documentation/appkit) | Editor de código e integración con el sistema. |
| [SwiftData](https://developer.apple.com/xcode/swiftdata/) | Persistencia local del código y el progreso. |
| [Foundation Models](https://developer.apple.com/documentation/foundationmodels) | Mentor educativo con el modelo de Apple Intelligence en el dispositivo. |
| [URLSession](https://developer.apple.com/documentation/foundation/urlsession) | Conexión con el servidor local del mentor (LM Studio u Ollama), sin SDK de terceros. |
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
    G -. "Mentor opcional" .-> I["Modelo local · LM Studio u Ollama"]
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
│   ├── Mentor/           # Mentor educativo (Apple Intelligence y modelo local)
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

> [!WARNING]
> **Problema conocido:** con el formato actual del proyecto (`project.xcproj`), Xcode no lee el test plan `kontrol-code.xctestplan`: **⌘U** no encuentra tests y `xcodebuild test` falla con «the test plan could not be read». Mientras se corrige, puedes comprobar al menos que los tests compilan:
>
> ```bash
> xcodebuild build -project kontrol-code.xcodeproj -target KontrolCodeTests -configuration Debug
> ```

Si tienes varias instalaciones de Xcode, asegúrate de seleccionar la correcta. Los comandos presuponen que la firma, la toolchain y el entorno de Xcode están configurados. La ejecución completa de la suite y sus resultados deberán verificarse antes de cada release.

Las pruebas de integración comprueban que la solución de referencia supera los tests y que el código inicial no los supera todavía. No reduzcas o elimines comprobaciones válidas para conseguir resultados satisfactorios.

## Privacidad y seguridad

- El código y el progreso del alumno se almacenan localmente con SwiftData.
- No se requiere cuenta ni se ha implementado un servidor propio ni analíticas.
- El mentor está desactivado por defecto. Apple Intelligence utiliza el modelo del dispositivo y el modelo local, el servidor de LM Studio u Ollama que indiques; ninguno necesita cuenta ni claves de API.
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
| Mentor educativo | Integración opcional con Foundation Models y con modelos locales (LM Studio u Ollama). | Implementado |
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
