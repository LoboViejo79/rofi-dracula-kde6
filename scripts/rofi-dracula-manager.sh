#!/usr/bin/env bash
set -Eeuo pipefail

readonly APP="Rofi Dracula KDE 6"
readonly ROFI_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/rofi"
readonly BACKUP_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/rofi-dracula-kde6/backups"
readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly PROJECT_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"
readonly THEMES_DIR="$PROJECT_DIR/themes"
readonly TEMPLATE_CONFIG="$PROJECT_DIR/config.rasi"

info() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }
ok()   { printf '\033[1;32m✔ %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33mADVERTENCIA: %s\033[0m\n' "$*" >&2; }
die()  { printf '\033[1;31mERROR: %s\033[0m\n' "$*" >&2; exit 1; }

pause() {
    printf '\nPresiona Enter para continuar...'
    read -r _
}

usage() {
    cat <<'EOF'
Uso:
  ./scripts/rofi-dracula-manager.sh
  ./scripts/rofi-dracula-manager.sh --help

Este instalador interactivo prepara Rofi, instala dependencias recomendadas y
aplica un estilo Dracula listo para KDE Plasma 6.
EOF
}

confirm() {
    local message="$1"
    printf '%s [s/N]: ' "$message"
    read -r answer
    [[ ${answer,,} == "s" || ${answer,,} == "si" || ${answer,,} == "sí" ]]
}

require_normal_user() {
    [[ $EUID -ne 0 ]] || die "Ejecuta este script como usuario normal, sin sudo."
}

detect_package_manager() {
    if command -v pacman >/dev/null 2>&1; then
        printf '%s\n' "pacman"
    elif command -v apt-get >/dev/null 2>&1; then
        printf '%s\n' "apt"
    elif command -v dnf >/dev/null 2>&1; then
        printf '%s\n' "dnf"
    else
        printf '%s\n' "unknown"
    fi
}

install_dependencies() {
    info "Comprobando e instalando dependencias para Rofi, iconos y fuentes"
    local manager
    manager="$(detect_package_manager)"

    case "$manager" in
        pacman)
            warn "Esta operación usa sudo para instalar paquetes del sistema."
            confirm "¿Deseas instalar Rofi, iconos y fuentes recomendadas?" || { warn "Instalación cancelada."; return; }
            sudo pacman -S --needed rofi xdg-utils breeze-icons papirus-icon-theme adwaita-icon-theme hicolor-icon-theme ttf-jetbrains-mono
            ;;
        apt)
            warn "Se actualizará la caché de paquetes y se instalarán dependencias de forma no interactiva."
            confirm "¿Deseas continuar?" || { warn "Instalación cancelada."; return; }
            sudo apt-get update
            sudo apt-get install -y rofi xdg-utils breeze-icon-theme papirus-icon-theme adwaita-icon-theme hicolor-icon-theme fonts-jetbrains-mono
            ;;
        dnf)
            warn "Se instalarán paquetes recomendados con dnf."
            confirm "¿Deseas continuar?" || { warn "Instalación cancelada."; return; }
            sudo dnf install -y rofi xdg-utils breeze-icon-theme papirus-icon-theme adwaita-icon-theme hicolor-icon-theme jetbrains-mono-fonts
            ;;
        *)
            die "No se detectó un gestor de paquetes compatible. Prueba con Arch, Debian/Ubuntu o Fedora."
            ;;
    esac

    command -v rofi >/dev/null 2>&1 || die "Rofi no quedó disponible después de la instalación."
    ok "Dependencias listas."
}

backup_config() {
    mkdir -p "$BACKUP_ROOT"
    local stamp target
    stamp="$(date +%Y%m%d-%H%M%S)"
    target="$BACKUP_ROOT/$stamp"
    mkdir -p "$target"

    if [[ -d "$ROFI_DIR" ]]; then
        cp -a -- "$ROFI_DIR" "$target/rofi"
        ok "Copia creada en: $target/rofi"
    else
        printf '%s\n' "No existía configuración previa." > "$target/SIN_CONFIGURACION_PREVIA.txt"
        ok "Se registró que no existía configuración previa: $target"
    fi
}

detect_icon_themes() {
    {
        find /usr/share/icons -maxdepth 1 -mindepth 1 -type d -printf '%f\n' 2>/dev/null || true
        find "$HOME/.local/share/icons" -maxdepth 1 -mindepth 1 -type d -printf '%f\n' 2>/dev/null || true
    } | sort -u
}

choose_icon_theme() {
    local preferred="breeze-dark"
    if detect_icon_themes | grep -Fxq "$preferred"; then
        printf '%s\n' "$preferred"
        return
    fi

    local default_candidates=("breeze-dark" "breeze" "Papirus-Dark" "Papirus" "Adwaita")
    local candidate
    for candidate in "${default_candidates[@]}"; do
        if detect_icon_themes | grep -Fxq "$candidate"; then
            printf '%s\n' "$candidate"
            return
        fi
    done

    mapfile -t icons < <(detect_icon_themes)
    if ((${#icons[@]} == 0)); then
        printf '%s\n' "$preferred"
        return
    fi

    info "Temas de iconos detectados"
    local i
    for i in "${!icons[@]}"; do
        printf '%3d) %s\n' "$((i+1))" "${icons[$i]}"
    done
    printf 'Selecciona un tema [1-%d] o Enter para %s: ' "${#icons[@]}" "$preferred"
    read -r choice
    if [[ "$choice" =~ ^[0-9]+$ ]] && ((choice >= 1 && choice <= ${#icons[@]})); then
        printf '%s\n' "${icons[$((choice-1))]}"
    else
        printf '%s\n' "$preferred"
    fi
}

choose_theme() {
    local theme_files=()
    mapfile -t theme_files < <(find "$THEMES_DIR" -maxdepth 1 -type f -name '*.rasi' | sort)
    (( ${#theme_files[@]} > 0 )) || die "No se encontraron temas en $THEMES_DIR"

    info "Estilos Dracula disponibles"
    local i
    for i in "${!theme_files[@]}"; do
        printf '%3d) %s\n' "$((i+1))" "$(basename "${theme_files[$i]}" .rasi)"
    done
    printf 'Selecciona un estilo [1-%d]: ' "${#theme_files[@]}"
    read -r choice
    if [[ "$choice" =~ ^[0-9]+$ ]] && ((choice >= 1 && choice <= ${#theme_files[@]})); then
        printf '%s\n' "$(basename "${theme_files[$((choice-1))]}" .rasi)"
    else
        printf '%s\n' "dracula-grid"
    fi
}

apply_theme() {
    info "Aplicando el tema seleccionado"
    command -v rofi >/dev/null 2>&1 || install_dependencies
    command -v rofi >/dev/null 2>&1 || die "Rofi no está disponible."

    backup_config
    mkdir -p "$ROFI_DIR"

    local theme_name icon_theme font_name
    theme_name="$(choose_theme)"
    icon_theme="$(choose_icon_theme)"
    font_name="JetBrains Mono 11"

    cp -f -- "$THEMES_DIR/${theme_name}.rasi" "$ROFI_DIR/${theme_name}.rasi"
    cat > "$ROFI_DIR/config.rasi" <<EOF
configuration {
    modi: "drun";
    show-icons: true;
    icon-theme: "$icon_theme";
    drun-display-format: "{name}";
    display-drun: "";
    matching: "fuzzy";
    sort: true;
    terminal: "konsole";
    font: "$font_name";
}

@theme "$theme_name"
EOF

    ok "Tema instalado: $theme_name"
    ok "Tema de iconos: $icon_theme"
    ok "Fuente configurada: $font_name"
    printf '\nPrueba rápida: rofi -show drun\n'
}

create_kde_launcher_entry() {
    mkdir -p "$HOME/.local/share/applications"
    cat > "$HOME/.local/share/applications/rofi-launcher.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Rofi Launcher
Exec=rofi -show drun
Terminal=false
Categories=Utility;
Icon=system-run
EOF
    ok "Se creó $HOME/.local/share/applications/rofi-launcher.desktop"
}

show_kde_help() {
    cat <<'EOF'

CONFIGURACIÓN RÁPIDA PARA KDE PLASMA 6
====================================
1. Abre Preferencias del sistema.
2. Entra en Teclado → Atajos.
3. Añade un elemento de tipo «Comando o script».
4. Nombre: Rofi Launcher
5. Comando: rofi -show drun
6. Asigna Meta+Espacio.
7. Si aparece conflicto, elimina Meta+Espacio de KRunner.
8. Pulsa Aplicar.

También puedes usar el acceso creado en:
$HOME/.local/share/applications/rofi-launcher.desktop
EOF
}

restore_backup() {
    [[ -d "$BACKUP_ROOT" ]] || die "No existe el directorio de copias: $BACKUP_ROOT"
    mapfile -t backups < <(find "$BACKUP_ROOT" -mindepth 1 -maxdepth 1 -type d -printf '%p\n' | sort -r)
    ((${#backups[@]} > 0)) || die "No se encontraron copias de seguridad."

    info "Copias disponibles"
    local i
    for i in "${!backups[@]}"; do
        printf '%3d) %s\n' "$((i+1))" "$(basename "${backups[$i]}")"
    done
    printf 'Selecciona una copia [1-%d]: ' "${#backups[@]}"
    read -r choice
    [[ "$choice" =~ ^[0-9]+$ ]] && ((choice >= 1 && choice <= ${#backups[@]})) || { warn "Selección no válida."; return; }

    local selected="${backups[$((choice-1))]}"
    warn "La restauración reemplazará la configuración actual de Rofi en $ROFI_DIR."
    confirm "¿Restaurar esta copia?" || { warn "Restauración cancelada."; return; }

    backup_config
    rm -rf -- "$ROFI_DIR"
    if [[ -d "$selected/rofi" ]]; then
        cp -a -- "$selected/rofi" "$ROFI_DIR"
        ok "Configuración restaurada."
    else
        mkdir -p "$ROFI_DIR"
        ok "Se recreó el directorio de configuración vacío."
    fi
}

test_launcher() {
    command -v rofi >/dev/null 2>&1 || die "Rofi no está instalado."
    info "Abriendo el lanzador de aplicaciones"
    rofi -show drun
}

main_menu() {
    while true; do
        clear
        printf '\033[1;35m%s\033[0m\n' "$APP"
        printf '%s\n' "========================================"
        printf '%s\n' \
            "1) Instalar dependencias y fuentes" \
            "2) Aplicar un estilo Dracula" \
            "3) Crear acceso de KDE para rofi" \
            "4) Restaurar copia de seguridad" \
            "5) Mostrar ayuda de KDE" \
            "6) Probar el lanzador" \
            "7) Salir"
        printf '%s' "Elige una opción: "
        read -r choice
        case "$choice" in
            1) install_dependencies ;;
            2) apply_theme ;;
            3) create_kde_launcher_entry ;;
            4) restore_backup ;;
            5) show_kde_help ;;
            6) test_launcher ;;
            7) exit 0 ;;
            *) warn "Opción no válida." ;;
        esac
        pause
    done
}

main() {
    [[ "${1:-}" == "--help" ]] && { usage; exit 0; }
    require_normal_user
    main_menu
}

main "$@"
