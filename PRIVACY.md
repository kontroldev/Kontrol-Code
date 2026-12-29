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
- **Proveedores externos (ChatGPT, Copilot, otros):** no están implementados. Si se añaden en el
  futuro, serán opcionales y requerirán consentimiento explícito.
