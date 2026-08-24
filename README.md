# Workspaces Hyprland 6–10

Plugin de Codex para Omarchy/Hyprland. Reproduce el esquema de dos monitores
que usamos:

- monitor principal a la derecha: workspaces `1`–`5`;
- monitor secundario a la izquierda: workspaces `6`–`10`;
- las teclas `Super+6`, `Super+7`, `Super+8`, `Super+9` y `Super+0` abren
  los workspaces `6`, `7`, `8`, `9` y `10` respectivamente;
- `Super+←/→` recorre únicamente el grupo del monitor enfocado;
- `Ctrl+Super+←/→` cambia el monitor enfocado sin mover la ventana.

## Uso rápido

Copiá esta carpeta al directorio de plugins de tu amigo. Si usa Codex, puede
pedirle al agente que configure el layout o ejecutar el instalador desde la
raíz del plugin:

```bash
bash scripts/install.sh --primary DP-1 --secondary HDMI-A-1
```

Antes de instalar, se pueden consultar los nombres reales con:

```bash
hyprctl monitors all
```

Si las salidas son distintas, reemplazá los argumentos. Por ejemplo:

```bash
bash scripts/install.sh --primary DP-2 --secondary HDMI-A-2
```

El instalador conserva backups en `~/.config/hypr/` y valida la configuración
con `hyprctl reload` y `hyprctl configerrors` cuando Hyprland está disponible.
Usá `--dry-run` para revisar los cambios sin aplicarlos, o `--no-reload` si lo
estás preparando fuera de una sesión de Hyprland.

## Qué modifica

- `~/.config/hypr/monitors.lua`: posición de los monitores y reglas
  persistentes para los grupos `1–5` y `6–10`.
- `~/.config/hypr/bindings.lua`: un bloque identificado y reemplazable con
  los atajos de workspaces y de cambio de monitor.

No modifica los defaults de Omarchy en `/usr/share/omarchy/` ni incluye los
atajos personales de capturas, ChatGPT u Omasnap.

## Documentación verificada

La implementación sigue el modelo actual de Omarchy/Hyprland:

- [Omarchy: Dotfiles](https://omarchy.org/manual/dotfiles/): cambios de usuario
  en `~/.config`, con `monitors.lua` para monitores y `bindings.lua` para
  atajos.
- [Hyprland: Monitors](https://wiki.hypr.land/Configuring/Basics/Monitors/):
  `hl.monitor`, posiciones virtuales y `hyprctl monitors all`.
- [Hyprland: Workspace Rules](https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/):
  `hl.workspace_rule`, `monitor`, `default` y `persistent`.

Las páginas fueron consultadas el 23 de agosto de 2026. Como la documentación
oficial señala que las posiciones se expresan en coordenadas del layout y que
las reglas Lua son el formato actual, el instalador deja `preferred`, posición
explícita y escala 1 como valores predeterminados para pantallas 1080p.
