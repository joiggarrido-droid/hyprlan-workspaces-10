#!/usr/bin/env bash
set -euo pipefail

plugin_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
template="${plugin_dir}/templates/monitors.lua.tmpl"
snippet="${plugin_dir}/templates/bindings-workspaces.lua.snippet"
config_dir="${XDG_CONFIG_HOME:-${HOME}/.config}/hypr"
monitors_file="${config_dir}/monitors.lua"
bindings_file="${config_dir}/bindings.lua"

primary_output="DP-1"
secondary_output="HDMI-A-1"
primary_position="1920x0"
secondary_position="0x0"
mode="preferred"
dry_run=false
no_reload=false

usage() {
  cat <<'USAGE'
Uso:
  bash scripts/install.sh [opciones]

Opciones:
  --primary OUTPUT        Monitor de la derecha, workspaces 1–5 (default: DP-1)
  --secondary OUTPUT      Monitor de la izquierda, workspaces 6–10 (default: HDMI-A-1)
  --primary-position POS  Posición del monitor principal (default: 1920x0)
  --secondary-position POS Posición del secundario (default: 0x0)
  --mode MODE             Modo de monitor para ambos (default: preferred)
  --dry-run               Muestra los cambios y no modifica archivos
  --no-reload             No ejecuta hyprctl reload/configerrors
  -h, --help              Muestra esta ayuda

Ejemplo:
  bash scripts/install.sh --primary DP-2 --secondary HDMI-A-2
USAGE
}

die() {
  printf 'Error: %s\n' "$1" >&2
  exit 1
}

is_output_name() {
  [[ "$1" =~ ^[A-Za-z0-9._:-]+$ ]]
}

is_position() {
  [[ "$1" =~ ^-?[0-9]+x-?[0-9]+$ ]]
}

is_mode() {
  [[ "$1" =~ ^[A-Za-z0-9._+@x-]+$ ]]
}

while (($#)); do
  case "$1" in
    --primary)
      (($# >= 2)) || die "--primary necesita un nombre de salida"
      primary_output="$2"
      shift 2
      ;;
    --secondary)
      (($# >= 2)) || die "--secondary necesita un nombre de salida"
      secondary_output="$2"
      shift 2
      ;;
    --primary-position)
      (($# >= 2)) || die "--primary-position necesita una posición"
      primary_position="$2"
      shift 2
      ;;
    --secondary-position)
      (($# >= 2)) || die "--secondary-position necesita una posición"
      secondary_position="$2"
      shift 2
      ;;
    --mode)
      (($# >= 2)) || die "--mode necesita un modo"
      mode="$2"
      shift 2
      ;;
    --dry-run)
      dry_run=true
      shift
      ;;
    --no-reload)
      no_reload=true
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "opción desconocida: $1"
      ;;
  esac
done

is_output_name "$primary_output" || die "nombre inválido para --primary: $primary_output"
is_output_name "$secondary_output" || die "nombre inválido para --secondary: $secondary_output"
is_position "$primary_position" || die "posición inválida para --primary-position: $primary_position"
is_position "$secondary_position" || die "posición inválida para --secondary-position: $secondary_position"
is_mode "$mode" || die "modo inválido: $mode"

[[ -f "$template" ]] || die "no existe la plantilla: $template"
[[ -f "$snippet" ]] || die "no existe el bloque de atajos: $snippet"
[[ -d "$config_dir" ]] || die "no existe $config_dir; asegurate de usar Omarchy/Hyprland"
[[ -f "$monitors_file" ]] || die "no existe $monitors_file"

tmp_monitor="$(mktemp)"
tmp_bindings="$(mktemp)"
trap 'rm -f "$tmp_monitor" "$tmp_bindings"' EXIT

sed \
  -e "s|__PRIMARY_OUTPUT__|${primary_output}|g" \
  -e "s|__SECONDARY_OUTPUT__|${secondary_output}|g" \
  -e "s|__PRIMARY_POSITION__|${primary_position}|g" \
  -e "s|__SECONDARY_POSITION__|${secondary_position}|g" \
  -e "s|__MODE__|${mode}|g" \
  "$template" > "$tmp_monitor"

begin_marker="-- >>> hyprland-workspaces-6-10 BEGIN >>>"
end_marker="-- <<< hyprland-workspaces-6-10 END <<<"

if [[ -f "$bindings_file" ]]; then
  awk -v begin="$begin_marker" -v end="$end_marker" '
    $0 == begin { inside = 1; next }
    $0 == end { inside = 0; next }
    !inside { print }
  ' "$bindings_file" > "$tmp_bindings"
else
  : > "$tmp_bindings"
fi

{
  printf '\n'
  sed -n '1,$p' "$snippet"
} >> "$tmp_bindings"

if "$dry_run"; then
  printf '%s\n' '--- monitors.lua (nuevo contenido) ---'
  sed -n '1,220p' "$tmp_monitor"
  printf '%s\n' '--- bindings.lua (bloque que se agregaría/reemplazaría) ---'
  sed -n '/hyprland-workspaces-6-10 BEGIN/,/hyprland-workspaces-6-10 END/p' "$tmp_bindings"
  exit 0
fi

timestamp="$(date +%Y%m%d-%H%M%S)"
backup_dir="$(mktemp -d "${config_dir}/hyprland-workspaces-6-10.backup.${timestamp}.XXXXXX")"
cp -p "$monitors_file" "${backup_dir}/monitors.lua"
if [[ -f "$bindings_file" ]]; then
  cp -p "$bindings_file" "${backup_dir}/bindings.lua"
fi

install -m 0644 "$tmp_monitor" "$monitors_file"
install -m 0644 "$tmp_bindings" "$bindings_file"

if ! "$no_reload" && command -v hyprctl >/dev/null 2>&1; then
  if ! hyprctl reload; then
    printf 'La recarga falló; el backup está en %s.\n' "$backup_dir" >&2
    exit 1
  fi

  errors="$(hyprctl configerrors 2>&1 || true)"
  if [[ -n "$(printf '%s\n' "$errors" | sed '/^[[:space:]]*$/d')" ]]; then
    printf 'Hyprland informó errores después de la recarga:\n%s\n' "$errors" >&2
    printf 'Backup disponible en: %s\n' "$backup_dir" >&2
    exit 1
  fi
fi

printf 'Layout instalado.\n'
printf '  principal:   %s (%s), workspaces 1–5\n' "$primary_output" "$primary_position"
printf '  secundario:  %s (%s), workspaces 6–10; 0 = 10\n' "$secondary_output" "$secondary_position"
printf '  backup:      %s\n' "$backup_dir"
