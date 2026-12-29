# Contribuir a Kontrol Code

¡Gracias por ayudar a otras personas a aprender Swift! La forma más útil de contribuir es
**añadir o mejorar retos**.

## Formato `.challenge`

Cada reto es un archivo de texto en `Untitled Project/Content/Challenges/es.lproj/` (español) y su
traducción con el mismo nombre de archivo y el mismo `id` en `en.lproj/` (inglés). Tiene cinco secciones
obligatorias, en este orden y sin contenido antes de la primera:

```
::: meta
{ ...JSON... }
::: statement
Enunciado en Markdown.
::: starter
Código inicial que ve el alumno (debe compilar y suspender los tests).
::: tests
import Testing
@testable import Solution
@Test("...") func ...() { #expect(...) }
::: solution
Solución de referencia (debe pasar todos los tests). No se muestra en la app.
```

### Campos de `meta`

| Campo | Regla |
| --- | --- |
| `id` | Único, en minúsculas con guiones (`^[a-z0-9]+(-[a-z0-9]+)*$`) |
| `version` | Entero > 0. Súbelo si cambias tests o firma |
| `number` | Posición en el catálogo; los números son contiguos desde 1 y únicos |
| `title`, `summary`, `signature` | Texto no vacío |
| `route` | `fundamentos`, `swift-idiomatico`, `swift-avanzado` o `testing` |
| `difficulty` | `principiante`, `intermedio` o `avanzado` |
| `origin` | `kind` (`original` o `adaptation`), `author`, `license`; las adaptaciones exigen `sourceURL` |
| `objectives`, `rubric` | Listas no vacías |
| `hints` | Al menos 2, de la más conceptual a la más concreta. Nunca la solución completa |
| `estimatedMinutes` | Entero > 0 |

### Reglas

- El nombre del archivo debe ser único (Xcode copia los recursos a una única carpeta).
- Los tests usan **Swift Testing** y `@testable import Solution`.
- Escribe tests de comportamiento: caso principal, casos límite y errores.
- Solo contenido original o con licencia compatible, citando la fuente en `origin`.

## Validación

Los tests comprueban automáticamente cada reto incluido en la app:

- `BundledCatalogTests`: el catálogo carga y cumple las reglas anteriores.
- `ChallengeRunnerIntegrationTests` (etiqueta `integration`): con el toolchain local, la
  **solución pasa** y la **plantilla falla**.

Antes de abrir un *pull request*, ejecuta la suite completa (ver README) y comprueba que no hay
avisos nuevos.

## Código

- Swift 6 con concurrencia estricta; APIs nativas y sin dependencias externas.
- Lógica en `Core/` (sin SwiftUI) y con tests; la UI en `Features/`.
- Accesibilidad: etiquetas en controles y soporte de VoiceOver.
