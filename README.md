# install-kitty

Instalador de [kitty](https://sw.kovidgoyal.net/kitty/) (emulador de terminal de
Kovid Goyal) con configuración personalizada para Linux.

## Uso rápido

Como usuario normal (recomendado):

```bash
curl -fsSL https://raw.githubusercontent.com/Richiestone18/install-kitty/main/install-kitty.sh | bash
```

O con sudo (el script respeta el home del usuario original mediante `SUDO_USER`):

```bash
curl -fsSL https://raw.githubusercontent.com/Richiestone18/install-kitty/main/install-kitty.sh | sudo bash
```

Solo re-aplicar la configuración (sin reinstalar kitty):

```bash
curl -fsSL https://raw.githubusercontent.com/Richiestone18/install-kitty/main/install-kitty.sh | bash -s -- --config-only
```

## Qué hace el script

1. Verifica que existan `curl`, `sed`, `grep` y `awk`.
2. Descarga y ejecuta el instalador oficial de kitty en `~/.local/kitty.app`.
3. Crea los enlaces `kitty` y `kitten` en `~/.local/bin`.
4. Instala los archivos `.desktop` en `~/.local/share/applications/` con rutas
   absolutas (`Exec` e `Icon`) para que aparezcan en el menú de aplicaciones.
5. Escribe un bloque de configuración en `~/.config/kitty/kitty.conf`:
   - **Ventana y fondo:** `background_opacity 0.75`, `dynamic_background_opacity yes`,
     `background_blur 20`, padding de 8 px, sin campana.
   - **Fuente:** `font_family monospace`, tamaño 12, ligaduras activadas.
   - **Cursor:** forma `beam`, parpadeo y estela.
   - **Mouse:** click derecho pega el portapapeles.
   - **Scrollback:** 10 000 líneas.
   - **Pestañas:** barra inferior estilo powerline con título numerado.
   - **Colores:** tema oscuro Tokyo Night completo.
   - **Atajos:** nuevas pestañas/ventanas, cambio de pestaña, tamaño de fuente
     y recarga de configuración.

El bloque va marcado con `# >>> install-kitty >>>` / `# <<< install-kitty <<<`
y se reemplaza completo al volver a correr el script (idempotente). Si ya existía
un `kitty.conf`, se guarda un respaldo `kitty.conf.bak-<fecha>` antes de tocarlo;
todo lo que esté fuera del bloque se respeta.

## Atajos (dentro de kitty)

| Secuencia | Acción |
|-----------|--------|
| **Click derecho** | Pegar texto del portapapeles |
| `Ctrl + Shift + A`, luego `M` | Aumentar opacidad |
| `Ctrl + Shift + A`, luego `L` | Disminuir opacidad |
| `Ctrl + Shift + A`, luego `1` | Volver a opaco (1.0) |
| `Ctrl + Shift + T` | Nueva pestaña en el mismo directorio |
| `Ctrl + Shift + Enter` | Dividir ventana |
| `Ctrl + Shift + flechas` | Cambiar de pestaña |
| `Ctrl + Shift + Alt + flechas` | Mover pestaña |
| `Ctrl + Shift + Alt + T` | Renombrar pestaña |
| `Ctrl + Shift + +` / `-` / `0` | Tamaño de fuente |
| `Ctrl + Shift + F5` | Recargar configuración sin cerrar |

## Requisitos

- `curl`, `sed`, `grep`, `awk`
- No se requiere root: todo se instala en el `$HOME` del usuario.
- Si se ejecuta con `sudo`, el script usa el home del usuario original
  (`$SUDO_USER`) y no el de root.

## Variable de entorno para pruebas

`INSTALL_KITTY_HOME=/ruta` permite apuntar la instalación a un home alterno
(útil para probar el script en un sandbox sin tocar el sistema real).

## Origen

Basado en el archivo `kitty install.txt` con los pasos de instalación y
configuración de kitty.

## Licencia

Uso libre. Modifícalo a tu gusto.
