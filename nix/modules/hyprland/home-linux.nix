/**
Hyprland, configured in Lua, with a Spanish keyboard, fuzzel as the launcher and basic bindings on the Super key:

| Keys                  | Action                         |
| --------------------- | ------------------------------ |
| Super + Return        | Open the terminal              |
| Super + D             | Open the launcher              |
| Super + B             | Open the browser               |
| Super + Q             | Close the window               |
| Super + F             | Toggle fullscreen              |
| Super + V             | Toggle floating                |
| Super + arrows        | Move the focus                 |
| Super + 1…9           | Go to a workspace              |
| Super + Shift + 1…9   | Move the window to a workspace |
| Super + mouse buttons | Drag (left) or resize (right)  |
| Super + Shift + E     | Exit Hyprland                  |

The system installs Hyprland and its portal, so home-manager only writes the configuration.
*/
{lib, ...}: let
  lua = lib.generators.mkLuaInline;
  bind = keys: dispatcher: extra: {
    _args = [(lua ''mod .. " + ${keys}"'') (lua dispatcher)] ++ extra;
  };
  workspaces = lib.range 1 9;
in {
  programs.fuzzel.enable = true;

  wayland.windowManager.hyprland = {
    enable = true;
    package = null;
    portalPackage = null;

    settings = {
      mod._var = "SUPER";

      config = {
        input.kb_layout = "es";

        general = {
          gaps_in = 4;
          gaps_out = 8;
          border_size = 2;
        };

        decoration.rounding = 8;

        misc = {
          force_default_wallpaper = 0;
          disable_hyprland_logo = true;
        };
      };

      bind =
        [
          (bind "RETURN" ''hl.dsp.exec_cmd("ghostty")'' [])
          (bind "D" ''hl.dsp.exec_cmd("fuzzel")'' [])
          (bind "B" ''hl.dsp.exec_cmd("firefox")'' [])
          (bind "Q" "hl.dsp.window.close()" [])
          (bind "F" "hl.dsp.window.fullscreen()" [])
          (bind "V" ''hl.dsp.window.float({ action = "toggle" })'' [])
          (bind "left" ''hl.dsp.focus({ direction = "left" })'' [])
          (bind "right" ''hl.dsp.focus({ direction = "right" })'' [])
          (bind "up" ''hl.dsp.focus({ direction = "up" })'' [])
          (bind "down" ''hl.dsp.focus({ direction = "down" })'' [])
          (bind "mouse:272" "hl.dsp.window.drag()" [{mouse = true;}])
          (bind "mouse:273" "hl.dsp.window.resize()" [{mouse = true;}])
          (bind "SHIFT + E" "hl.dsp.exit()" [])
        ]
        ++ map (n: bind (toString n) "hl.dsp.focus({ workspace = ${toString n} })" []) workspaces
        ++ map (n: bind "SHIFT + ${toString n}" "hl.dsp.window.move({ workspace = ${toString n} })" []) workspaces;
    };
  };
}
