<div align="center">

<img width="2172" height="724" alt="Kontrol Code_ Aprende Swift, supera retos" src="https://github.com/user-attachments/assets/67756bde-9e92-4f6f-823f-a68431cd97e6" />


**Aprende Swift. Practica. Mejora con cada reto.**

Una aplicación nativa para macOS dedicada al aprendizaje práctico de Swift.

![Platform](https://img.shields.io/badge/Platform-macOS-000000?logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-6%2B-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-007AFF?logo=swift&logoColor=white)
![Swift Testing](https://img.shields.io/badge/Swift%20Testing-34C759?logo=swift&logoColor=white)
![Status](https://img.shields.io/badge/Estado-En%20desarrollo-orange)
[![Licencia](https://img.shields.io/badge/Licencia-PolyForm%20Noncommercial-blue)](LICENSE)

Un proyecto de [Kontrol App Studio](https://github.com/kontroldev).

</div>

---

## Sobre el proyecto

Kontrol Code nace con el objetivo de convertir el aprendizaje de Swift en una práctica habitual, accesible y estructurada. Una aplicación pensada para quienes están empezando a programar, quieren consolidar sus conocimientos o desean profundizar en el lenguaje.

La propuesta combina retos progresivos, un entorno de trabajo nativo para Mac y pruebas automatizadas que permiten comprobar el comportamiento del código y aprender de los errores.

El objetivo no es memorizar soluciones, sino entenderlas.

> [!NOTE]
> Kontrol Code se encuentra en una fase inicial de desarrollo y validación técnica. Las funcionalidades, tecnologías y requisitos descritos en este documento representan la dirección prevista del producto y pueden evolucionar antes de su lanzamiento.

## Funcionalidades previstas

- **Catálogo de retos:** ejercicios organizados por temática y dificultad.
- **Editor de código:** un espacio integrado para escribir y revisar soluciones en Swift.
- **Ejecución local:** compilación y validación de los ejercicios en el Mac, sujeta a la validación del motor de ejecución y su aislamiento.
- **Pruebas automatizadas:** resultados reproducibles, casos límite y diagnóstico de errores.
- **Pistas progresivas:** orientación para avanzar sin revelar directamente la solución.
- **Seguimiento del progreso:** registro local de retos completados e intentos.
- **Mentoría opcional:** explicaciones y sugerencias de mejora mediante proveedores compatibles, una vez validadas sus condiciones de acceso.

El aprendizaje básico no requerirá una cuenta ni dependerá de un servicio de mentoría externo.

## Ruta de aprendizaje

El catálogo inicial contempla **20 retos** distribuidos en cuatro bloques:

| Bloque | Contenido | Retos previstos |
| --- | --- | ---: |
| Fundamentos | Tipos, condiciones, bucles, funciones, cadenas y colecciones. | 6 |
| Swift idiomático | Optionals, gestión de errores, enumeraciones, estructuras, protocolos y extensiones. | 6 |
| Swift avanzado | Genéricos, closures, concurrencia, actores, inmutabilidad y transformación de datos. | 6 |
| Testing | Diseño de casos límite y pruebas parametrizadas. | 2 |

Los ejercicios se plantearán con objetivos claros, niveles de dificultad, criterios de aceptación y pruebas de referencia. Los retos que procedan de proyectos comunitarios conservarán su atribución y las condiciones de sus respectivas licencias.

## Tecnologías

La base tecnológica prevista apuesta por el ecosistema nativo de Apple.

| Tecnología | Propósito |
| --- | --- |
| [Swift](https://www.swift.org/) | Lenguaje principal del proyecto y de los ejercicios. |
| [SwiftUI](https://developer.apple.com/xcode/swiftui/) | Interfaz nativa para macOS. |
| [AppKit](https://developer.apple.com/documentation/appkit) | Integración con capacidades específicas de macOS cuando sea necesario. |
| [SwiftData](https://developer.apple.com/xcode/swiftdata/) | Persistencia local del progreso, pendiente de validación técnica. |
| [Swift Testing](https://developer.apple.com/xcode/swift-testing/) | Pruebas unitarias y validación del comportamiento de los ejercicios. |
| [Swift Package Manager](https://www.swift.org/documentation/package-manager/) | Gestión de paquetes y soporte para el motor de validación. |
| [XCTest](https://developer.apple.com/documentation/xctest) | Pruebas de interfaz e integración cuando corresponda. |

## Arquitectura

Kontrol Code seguirá un enfoque *local-first*, separando la experiencia de usuario, la ejecución del código y los servicios opcionales de mentoría.

```mermaid
flowchart TD
    A["Aplicación macOS"] --> B["Catálogo de retos"]
    A --> C["Editor de código"]
    A --> D["Progreso local"]
    C --> E["Motor de ejecución aislado"]
    B --> E
    E --> F["Compilación y pruebas"]
    F --> G["Resultados y diagnóstico"]
    G --> A
    A -. "Solicitud voluntaria" .-> H["Mentoría opcional"]
```

*Diagrama conceptual. La implementación y el mecanismo de aislamiento se definirán tras las pruebas de viabilidad.*

## Roadmap

| Hito | Alcance previsto | Estado |
| --- | --- | --- |
| Product Discovery | Visión del producto, análisis de alternativas y riesgos. | Completado |
| Validación técnica y definición | Compilador, aislamiento, pruebas de viabilidad, requisitos y prototipo. | Pendiente |
| Alpha | Editor, catálogo local, motor de validación, progreso y primeros 10 retos. | Planificado |
| Beta | 20 retos, mentoría opcional si resulta viable, accesibilidad y control de calidad. | Planificado |
| Lanzamiento | Distribución, documentación y apertura del proyecto a la comunidad. | Planificado |

No se ha anunciado una fecha de lanzamiento. La distribución pública dependerá de la validación técnica, de seguridad y de las licencias del contenido.

## Requisitos y puesta en marcha

Requisitos de desarrollo previstos:

- Un Mac con una versión compatible de macOS.
- Xcode con una toolchain compatible con Swift 6 o posterior.
- Git.

La versión mínima de macOS, la versión concreta de Xcode y los comandos reproducibles de compilación se documentarán cuando esté disponible la primera versión del proyecto.

Una vez publicado el código en este repositorio, podrás clonarlo con:

```bash
git clone https://github.com/kontroldev/kontrol-code.git
cd kontrol-code
```

Las instrucciones definitivas para abrir, compilar y ejecutar la aplicación se añadirán junto con la primera versión verificable. Mientras el repositorio sea privado, será necesario disponer de acceso autorizado.

## Testing y calidad

Las pruebas forman parte del proceso de desarrollo desde el inicio. La estrategia de calidad se basa en los siguientes principios:

- Verificar el comportamiento esperado a partir de los requisitos, incluidos casos normales, errores y casos límite.
- Escribir pruebas independientes, deterministas y reproducibles.
- Corregir la implementación cuando una prueba válida detecte un defecto, sin debilitar las comprobaciones para obtener un resultado satisfactorio.
- Evitar regresiones y documentar los casos que todavía no estén cubiertos.
- Registrar los resultados reales de compilación y ejecución de pruebas.

La configuración de los esquemas de Xcode y los comandos exactos de pruebas se incorporarán cuando existan en el repositorio.

## Privacidad y seguridad

La aplicación está concebida para mantener el progreso en el dispositivo y evitar un backend obligatorio.

El código de los ejercicios deberá ejecutarse en un entorno aislado, con límites de tiempo y sin acceso innecesario a archivos personales o a la red. Esta capacidad debe validarse antes de distribuir la aplicación.

**Aviso para la versión alpha:** la ejecución local de código no está aislada del sistema de archivos ni de la red. No ejecutes código de procedencia desconocida; consulta el [modelo de seguridad y sus limitaciones](docs/SECURITY.md).

Los servicios de mentoría serán opcionales. Cualquier envío de código o resultados a un proveedor externo requerirá una acción informada del usuario. La disponibilidad de cada integración dependerá de las condiciones del proveedor.

## Contribuciones

Kontrol Code es un proyecto colaborativo de código fuente disponible (*source available*) para fines no comerciales, sujeto a la licencia del repositorio. La apertura a la comunidad está condicionada a las comprobaciones previas de seguridad y distribución.

Las contribuciones pueden incluir:

- Nuevos retos de programación y casos de prueba.
- Mejoras de accesibilidad y experiencia de usuario.
- Correcciones de errores y mejoras de rendimiento.
- Documentación y traducciones.

Consulta [CONTRIBUTING.md](CONTRIBUTING.md) para conocer el formato de los retos, las pruebas requeridas y el proceso de revisión mediante pull requests.

## Licencia

El código propio de la aplicación Kontrol Code se ofrece bajo la [PolyForm Noncommercial License 1.0.0](LICENSE), para los usos permitidos por esa licencia. Esta licencia no se extiende automáticamente al catálogo de retos, sus enunciados, código inicial, tests o soluciones de procedencia externa o pendiente de verificar. Puedes estudiar, clonar, modificar y distribuir versiones con fines permitidos por ella. La explotación comercial que no esté autorizada por sus términos requiere permiso adicional del titular de los derechos.

El proyecto es *source available*, no software de código abierto en el sentido de la OSI. El nombre, logotipo e identidad visual de Kontrol Code y Kontrol App Studio no se licencian para identificar productos derivados ni insinuar afiliación. Consulta [NOTICE](NOTICE).

Los componentes y materiales de terceros conservan sus licencias y avisos. El catálogo existente está pendiente de una auditoría de procedencia y permisos; las declaraciones de licencia de sus metadatos no se consideran verificadas. No se debe publicar ni distribuir el catálogo ni la alpha existente hasta resolver esta revisión. Consulta [el registro de procedencia](docs/CHALLENGE_SOURCES.md). Esta política no revoca derechos que ya se hayan concedido válidamente bajo otras licencias.

## Autor

**Raúl Gallego** · Kontrol App Studio

Desarrollo de aplicaciones nativas para el ecosistema Apple.

[GitHub — @kontroldev](https://github.com/kontroldev)

---

<div align="center">

**Kontrol App Studio**

Aprender. Crear. Evolucionar.

</div>
