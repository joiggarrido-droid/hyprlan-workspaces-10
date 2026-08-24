---
name: hyprland-monitor-workspaces
description: Configure an Omarchy/Hyprland dual-monitor layout with persistent workspaces 1–5 and 6–10, including Super+6/7/8/9/0 and monitor-focused navigation. Use when a user asks to reproduce or adapt this monitor and workspace arrangement.
---

# Workspaces Hyprland 6–10

Aplicá este skill cuando el usuario quiera reproducir el layout de dos
monitores que usa este plugin. El objetivo es que cada monitor tenga su propio
grupo de cinco workspaces persistentes:

- monitor principal, a la derecha: `1–5`, con workspace por defecto `1`;
- monitor secundario, a la izquierda: `6–10`, con workspace por defecto `6`;
- las teclas `Super+6`, `Super+7`, `Super+8`, `Super+9` y `Super+0` apuntan a
  `6`, `7`, `8`, `9` y `10` respectivamente. `0` es la forma de acceder al
  workspace 10 desde la fila numérica;
- `Super+←` y `Super+→` recorren solamente el grupo del monitor enfocado;
- `Ctrl+Super+←` y `Ctrl+Super+→` cambian el monitor enfocado sin mover la
  ventana activa. La inversión de las flechas es intencional para que el
  recorrido lógico de números sea coherente.

## Procedimiento

1. Confirmá que el equipo usa Omarchy/Hyprland y que la configuración Lua se
   carga desde `~/.config/hypr/`.
2. Leé los monitores reales con `hyprctl monitors all`. No asumas que se llaman
   `DP-1` y `HDMI-A-1`; si los nombres cambian, adaptá los argumentos del
   instalador.
3. Revisá `~/.config/hypr/monitors.lua` y `bindings.lua` antes de modificar.
   Conservá los cambios personales que no estén relacionados con este layout.
4. Preferí el instalador incluido en el plugin:

   ```bash
   bash scripts/install.sh --primary DP-1 --secondary HDMI-A-1
   ```

   Cambiá `DP-1` y `HDMI-A-1` por las salidas reales. Para revisar sin
   escribir, usá `--dry-run`.
5. El instalador hace backup de ambos archivos y agrega en `bindings.lua` un
   bloque con marcadores `hyprland-workspaces-6-10`. Si el bloque ya existe,
   lo reemplaza en lugar de duplicarlo.
6. Después de cualquier cambio, ejecutá:

   ```bash
   hyprctl reload
   hyprctl configerrors
   ```

   `hyprctl configerrors` debe quedar vacío. Si se está preparando la
   configuración sin una sesión activa, usá `--no-reload` y validá al iniciar
   Hyprland.

## Referencias oficiales

La estructura se basa en la documentación de [Omarchy sobre dotfiles](https://omarchy.org/manual/dotfiles/),
la guía actual de [monitores de Hyprland](https://wiki.hypr.land/Configuring/Basics/Monitors/)
y la guía de [workspace rules](https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/).
Estas referencias confirman el uso de `~/.config/hypr/monitors.lua`,
`~/.config/hypr/bindings.lua`, `hl.monitor`, `hl.workspace_rule` y
`hyprctl monitors all`.

## Reglas de seguridad

- Modificá solamente `~/.config/hypr/`; nunca edites `/usr/share/omarchy/`.
- No reemplaces silenciosamente archivos con configuraciones no relacionadas:
  el instalador conserva backups y solamente reemplaza `monitors.lua` y el
  bloque marcado de `bindings.lua`.
- Si el usuario ya tiene atajos personalizados para `Super+6` a `Super+0`,
  explicá que este layout los reasigna para garantizar el acceso a los
  workspaces 6–10.
- No agregues los atajos personales de capturas, ChatGPT u Omasnap de la
  máquina de origen salvo que el usuario los pida explícitamente.
