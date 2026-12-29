# Modelo de seguridad del ejecutor

## Contexto

Kontrol Code compila y ejecuta **código que escribe el propio usuario**, igual que Xcode o un
Playground. No ejecuta código descargado de terceros: los retos vienen incluidos en la app y su
código de tests forma parte del repositorio revisado.

Por eso la app **no usa App Sandbox**: un proceso con sandbox no puede lanzar el toolchain de Swift
del sistema. Se distribuye fuera de la App Store (GitHub) con *Hardened Runtime*.

## Medidas aplicadas

| Riesgo | Medida |
| --- | --- |
| Bucles infinitos o bloqueos | Límite de tiempo (compilación 240 s, tests 15 s) |
| Procesos huérfanos | Cada ejecución crea su propio grupo de procesos (`POSIX_SPAWN_SETPGROUP`) y, al agotar el tiempo o cancelarse, se envía `SIGKILL` a todo el grupo. Los grupos activos se registran y se matan también al cerrar la app (`applicationWillTerminate`) |
| Salida descontrolada (p. ej. `print` en un bucle infinito) | Se vigila el tamaño del archivo de salida y se detiene el proceso si supera 16 MB; solo se leen los primeros 256 KB de la salida y 4 MB del flujo de eventos |
| Fuga de credenciales por variables de entorno | Entorno mínimo: `PATH`, `HOME`, `TMPDIR`, `LANG`, `NO_COLOR` y `DEVELOPER_DIR` si existe |
| Descriptores heredados | `POSIX_SPAWN_CLOEXEC_DEFAULT` |
| Ejecuciones simultáneas del mismo reto | Cola serie por directorio de trabajo |
| Rutas personales en la salida o en el prompt del mentor | Sanitizado de rutas (`<reto>`, `~`) |
| Inyección de instrucciones al mentor | El código del alumno va delimitado y las instrucciones lo tratan como datos; el veredicto funcional lo deciden los tests, no la IA |

## Limitaciones conocidas

- **No hay aislamiento de red ni de sistema de archivos**: el código del alumno se ejecuta con
  los permisos del usuario. Un aislamiento real requiere una máquina virtual
  (p. ej. framework Virtualization) y queda como trabajo futuro.
- No hay límites de memoria ni de CPU más allá del tiempo.

## Reportar una vulnerabilidad

Abre un aviso privado de seguridad (*Security advisory*) en el repositorio de GitHub en lugar de
un issue público.
