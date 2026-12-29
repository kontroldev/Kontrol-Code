# Privacidad

Kontrol Code funciona **íntegramente en tu Mac**.

- **Sin servidor propio, sin cuentas y sin analíticas.** La app no envía datos a ningún sitio.
- **Tu código y tu progreso** se guardan localmente con SwiftData (en `~/Library/Application Support`).
  Puedes borrarlos desde *Ajustes → Privacidad → Borrar progreso local…*.
- **Ejecución de retos:** se compila con tu toolchain de Swift en
  `~/Library/Caches/KontrolCode/Workspaces`. Los procesos hijos reciben un entorno mínimo
  (no heredan tokens ni claves de tus variables de entorno).
- **Mentor con Apple Intelligence (opcional, desactivado por defecto):** usa el modelo de
  Foundation Models **en el dispositivo**. Recibe el enunciado, tu código (recortado a 6000
  caracteres), el resumen de los tests y la rúbrica, con rutas personales anonimizadas.
- **Proveedores externos (OpenAI, Anthropic, GitHub Models), opcionales y desactivados por
  defecto:** solo se usan si guardas tu propia clave de API o token (o inicias sesión con GitHub, que
  solo concede el permiso de lectura de modelos) y activas ese proveedor como mentor. Al pedir una revisión, la app envía al proveedor elegido **los mismos datos** que a
  Apple Intelligence (enunciado, código recortado, resumen de tests y rúbrica, sin rutas
  personales), directamente desde tu Mac y sin pasar por ningún servidor propio. Se aplica la
  política de privacidad de ese proveedor. Las claves se guardan en el Llavero de macOS y nunca en
  preferencias ni ficheros; puedes borrarlas desde Ajustes.
