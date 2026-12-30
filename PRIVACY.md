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
- **Mentor con un modelo local (LM Studio u Ollama), opcional y desactivado por defecto:** la app
  envía **los mismos datos** que a Apple Intelligence al servidor que indiques en Ajustes (por
  defecto `http://localhost:1234/v1`). Si el servidor está en tu Mac, nada sale del equipo. Si
  escribes la dirección de otra máquina, los datos viajan a ella por la red sin cifrar.
- **Sin claves ni cuentas para el mentor:** la app no guarda claves de API ni tokens.
- **Mentores retirados:** las versiones anteriores permitían usar ChatGPT (OpenAI) y Claude
  (Anthropic) con una clave de API, y GitHub Models con un token de GitHub. Al actualizar, la app
  borra esas claves y tokens del Llavero de macOS.
