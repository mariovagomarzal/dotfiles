/**
Catppuccin colours for Hyprland's window borders, from the `colors` table that its Hyprland theme defines.
*/
{lib, ...}: {
  wayland.windowManager.hyprland.settings.config.general.col = {
    active_border = lib.generators.mkLuaInline "colors.accent";
    inactive_border = lib.generators.mkLuaInline "colors.surface0";
  };
}
