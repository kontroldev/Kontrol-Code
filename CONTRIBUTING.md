# Contribuir a Kontrol Code

¡Gracias por ayudar a otras personas a aprender Swift! La forma más útil de contribuir es
**añadir o mejorar retos**.

## Flujo de colaboración

1. Crea un fork del repositorio público y clónalo.
2. Crea una rama descriptiva para tu cambio.
3. Aplica cambios de alcance reducido, ejecuta las pruebas y documenta su resultado.
4. Abre un pull request hacia `main`, con una explicación del cambio y su motivación.
5. El mantenedor revisará la aportación antes de incorporarla. Los cambios no se integran automáticamente.

## Licencia y procedencia

El código propio de la aplicación se ofrece bajo la [PolyForm Noncommercial License 1.0.0](LICENSE). El contenido educativo y la identidad visual se rigen de forma separada por la [política de contenido](LICENSE-CONTENT.md), sin perjuicio de los permisos específicos aplicables.

- Al aportar código de la aplicación bajo la licencia del repositorio, autorizas su uso conforme a los términos de PolyForm Noncommercial.
- Para un reto nuevo genuinamente original que decidas aportar bajo los términos no comerciales del proyecto, declara `PolyForm-Noncommercial-1.0.0` en `origin.license` e identifica tu autoría. Si propones otra licencia o un permiso específico, documéntalo y acuerda su compatibilidad con el mantenedor antes de integrar la aportación.
- Las adaptaciones autorizadas conservan su licencia, autoría y atribución. No copies enunciados, código, pruebas, soluciones ni traducciones de terceros sin comprobar el permiso. Registra la fuente en [CHALLENGE_SOURCES.md](docs/CHALLENGE_SOURCES.md).
- Los derechos no se transfieren automáticamente al mantenedor. Cualquier autorización comercial adicional o cambio de licencia deberá acordarse expresamente con los titulares correspondientes.
- Los retos existentes requieren una auditoría de procedencia antes de su distribución. La revisión de una contribución al catálogo no sustituye esa auditoría.

No incluyas credenciales, datos personales ni material que no tengas permiso de compartir. No utilices los nombres o logotipos del proyecto para presentar una versión derivada como oficial.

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
