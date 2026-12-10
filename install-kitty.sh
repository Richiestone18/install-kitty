#!/bin/bash
# =============================================================================
# install-kitty.sh — Instalador de kitty con configuración personalizada
#
# Descarga e instala kitty (emulador de terminal de Kovid Goyal) desde el
# instalador oficial, crea los enlaces en ~/.local/bin, instala los archivos
# .desktop y aplica una configuración personalizada: opacidad, fuente, tema
# oscuro (Tokyo Night), scrollback, barra de pestañas y atajos.
#
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/Richiestone18/install-kitty/main/install-kitty.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/Richiestone18/install-kitty/main/install-kitty.sh | sudo bash
#
#   # Solo re-aplicar la configuración (sin reinstalar kitty):
#   curl -fsSL https://raw.githubusercontent.com/Richiestone18/install-kitty/main/install-kitty.sh | bash -s -- --config-only
#
# Requisitos: curl, sed, grep, awk. No requiere privilegios de root (se instala
# en $HOME del usuario). Si se ejecuta con sudo, se usa el home del usuario
# original (SUDO_USER) y no el de root.
# =============================================================================
set -euo pipefail

CONFIG_ONLY=0
for arg in "$@"; do
    case "$arg" in
        --config-only) CONFIG_ONLY=1 ;;
        -h|--help)
            echo "Uso: install-kitty.sh [--config-only]"
            echo "  --config-only  Solo re-aplica ~/.config/kitty/kitty.conf (no instala kitty)."
            exit 0
            ;;
    esac
done

# Detectar el usuario real y su home (funciona con o sin sudo)
REAL_USER="${SUDO_USER:-$(whoami)}"
REAL_HOME="$(getent passwd "$REAL_USER" | cut -d: -f6)"
# Override para pruebas/instalaciones en un home alterno:
if [ -n "${INSTALL_KITTY_HOME:-}" ]; then
    REAL_HOME="$INSTALL_KITTY_HOME"
fi
if [ -z "$REAL_HOME" ] || [ ! -d "$REAL_HOME" ]; then
    echo "ERROR: no se pudo determinar el home de '$REAL_USER'" >&2
    exit 1
fi

export HOME="$REAL_HOME"

echo "[install-kitty] Usuario: $REAL_USER"
echo "[install-kitty] Home:    $REAL_HOME"

# ---------------------------------------------------------------------------
# Dependencias
# ---------------------------------------------------------------------------
echo "[0/5] Verificando dependencias..."
for cmd in curl sed grep awk; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: falta '$cmd'. Instálalo con: sudo apt install $cmd" >&2
        exit 1
    fi
done

if [ "$CONFIG_ONLY" -eq 0 ]; then
    # -----------------------------------------------------------------------
    # 1. Instalador oficial
    # -----------------------------------------------------------------------
    echo "[1/5] Instalando kitty (instalador oficial)..."
    mkdir -p "$REAL_HOME/.cache"
    curl -L https://sw.kovidgoyal.net/kitty/installer.sh -o "$REAL_HOME/.cache/kitty-installer.sh"
    sh "$REAL_HOME/.cache/kitty-installer.sh"

    # -----------------------------------------------------------------------
    # 2. Enlaces en ~/.local/bin
    # -----------------------------------------------------------------------
    echo "[2/5] Creando enlaces en ~/.local/bin..."
    mkdir -p "$REAL_HOME/.local/bin"
    ln -sf "$REAL_HOME/.local/kitty.app/bin/kitty" "$REAL_HOME/.local/bin/kitty"
    ln -sf "$REAL_HOME/.local/kitty.app/bin/kitten" "$REAL_HOME/.local/bin/kitten"

    # -----------------------------------------------------------------------
    # 3. Entradas de escritorio
    # -----------------------------------------------------------------------
    echo "[3/5] Instalando entradas de escritorio..."
    mkdir -p "$REAL_HOME/.local/share/applications"
    cp "$REAL_HOME/.local/kitty.app/share/applications/kitty.desktop" "$REAL_HOME/.local/share/applications/"
    cp "$REAL_HOME/.local/kitty.app/share/applications/kitty-open.desktop" "$REAL_HOME/.local/share/applications/"
    HOME_ABS=$(readlink -f "$REAL_HOME")
    shopt -s nullglob
    DESKTOPS=("$REAL_HOME"/.local/share/applications/kitty*.desktop)
    shopt -u nullglob
    if [ ${#DESKTOPS[@]} -eq 0 ]; then
        echo "AVISO: no se encontraron archivos .desktop para parchear." >&2
    else
        for f in "${DESKTOPS[@]}"; do
            sed -i "s|Icon=kitty$|Icon=${HOME_ABS}/.local/kitty.app/share/icons/hicolor/256x256/apps/kitty.png|g" "$f"
            sed -i "s|Icon=kitty |Icon=${HOME_ABS}/.local/kitty.app/share/icons/hicolor/256x256/apps/kitty.png |g" "$f"
            sed -i "s|Exec=kitty$|Exec=${HOME_ABS}/.local/kitty.app/bin/kitty|g" "$f"
            sed -i "s|Exec=kitty |Exec=${HOME_ABS}/.local/kitty.app/bin/kitty |g" "$f"
        done
    fi
else
    echo "[1-3/5] Omitidos (--config-only)."
fi

# ---------------------------------------------------------------------------
# 4. Configuración personalizada (bloque idempotente con respaldo)
# ---------------------------------------------------------------------------
echo "[4/5] Aplicando configuración personalizada en ~/.config/kitty/kitty.conf..."
mkdir -p "$REAL_HOME/.config/kitty"
CONF="$REAL_HOME/.config/kitty/kitty.conf"
CONF_DIR="$(dirname "$CONF")"
TMP="$CONF.tmp.$$"

BLOCK_START='# >>> install-kitty >>>'
BLOCK_END='# <<< install-kitty <<<'

# Respaldo si el archivo ya existe (nunca se pierde un conf previo)
if [ -f "$CONF" ]; then
    BACKUP="$CONF.bak-$(date +%Y%m%d-%H%M%S)"
    cp "$CONF" "$BACKUP"
    echo "  Respaldo del config anterior: $BACKUP"
    # Quita el bloque previo del script (si existe) y las dos líneas sueltas
    # que agregaban versiones viejas del instalador, para no duplicarlas.
    awk -v s="$BLOCK_START" -v e="$BLOCK_END" '
        $0 == s { skip=1; next }
        $0 == e { skip=0; next }
        skip { next }
        $0 == "background_opacity 0.75" { next }
        $0 == "dynamic_background_opacity yes" { next }
        { print }
    ' "$CONF" > "$TMP"
else
    : > "$TMP"
fi

cat >> "$TMP" <<'KITTYCONF'
# >>> install-kitty >>>
# Generado por install-kitty — https://github.com/Richiestone18/install-kitty
# Este bloque se reemplaza completo al volver a correr el instalador.

# --- Ventana y fondo -------------------------------------------------------
background_opacity 0.75
dynamic_background_opacity yes
background_blur 20
window_padding_width 8
confirm_os_window_close 0
enable_audio_bell no

# --- Fuente ----------------------------------------------------------------
font_family monospace
bold_font auto
italic_font auto
bold_italic_font auto
font_size 12.0
adjust_line_height 100%
disable_ligatures never

# --- Cursor ----------------------------------------------------------------
cursor_shape beam
cursor_blink_interval 0.5
cursor_trail 3

# --- Mouse -----------------------------------------------------------------
# Click derecho pega el portapapeles (en vez del menú/extension de selección)
mouse_map right press ungrabbed paste_from_clipboard

# --- Scrollback ------------------------------------------------------------
scrollback_lines 10000
scrollback_pager_history_size 32
wheel_scroll_multiplier 5.0
touch_scroll_multiplier 1.0

# --- Pestañas --------------------------------------------------------------
tab_bar_edge bottom
tab_bar_style powerline
tab_powerline_style slanted
tab_title_template "{index}: {title}"
active_tab_font_style bold
inactive_tab_font_style normal
active_tab_foreground #1a1b26
active_tab_background #7aa2f7
inactive_tab_foreground #c0caf5
inactive_tab_background #24283b

# --- Colores (tema Tokyo Night) --------------------------------------------
foreground #c0caf5
background #1a1b26
selection_foreground #1a1b26
selection_background #7aa2f7
cursor #c0caf5
cursor_text_color #1a1b26
url_color #73daca
active_border_color #7aa2f7
inactive_border_color #414868
color0  #15161e
color8  #414868
color1  #f7768e
color9  #f7768e
color2  #9ece6a
color10 #9ece6a
color3  #e0af68
color11 #e0af68
color4  #7aa2f7
color12 #7aa2f7
color5  #bb9af7
color13 #bb9af7
color6  #7dcfff
color14 #7dcfff
color7  #a9b1d6
color15 #c0caf5

# --- Atajos ----------------------------------------------------------------
# Los de opacidad ya vienen en kitty: Ctrl+Shift+A, luego M / L / 1.
map ctrl+shift+t new_tab_with_cwd
map ctrl+shift+enter new_window_with_cwd
map ctrl+shift+right next_tab
map ctrl+shift+left previous_tab
map ctrl+shift+alt+right move_tab_forward
map ctrl+shift+alt+left move_tab_backward
map ctrl+shift+alt+t set_tab_title
map ctrl+shift+equal change_font_size all +1.0
map ctrl+shift+minus change_font_size all -1.0
map ctrl+shift+0 change_font_size all 0
map ctrl+shift+f5 load_config_file

# <<< install-kitty <<<
KITTYCONF

mv "$TMP" "$CONF"

# ---------------------------------------------------------------------------
# 5. Resumen
# ---------------------------------------------------------------------------
echo "[5/5] Listo."
echo "Kitty instalado en: $(command -v kitty || echo "$REAL_HOME/.local/bin/kitty")"
echo "Configuración aplicada: $CONF"
echo ""
echo "Atajos (dentro de Kitty):"
echo "  Ctrl + Shift + A, luego M  -> aumentar opacidad"
echo "  Ctrl + Shift + A, luego L  -> disminuir opacidad"
echo "  Ctrl + Shift + A, luego 1  -> volver a opaco"
echo "  Ctrl + Shift + T           -> nueva pestaña en el mismo directorio"
echo "  Ctrl + Shift + Enter       -> dividir ventana"
echo "  Ctrl + Shift + flechas     -> cambiar de pestaña"
echo "  Ctrl + Shift + + / - / 0   -> tamaño de fuente"
echo "  Click derecho              -> pegar texto del portapapeles"
echo "  Ctrl + Shift + F5          -> recargar configuración sin cerrar"
echo ""
echo "Fuente: https://github.com/Richiestone18/install-kitty"
