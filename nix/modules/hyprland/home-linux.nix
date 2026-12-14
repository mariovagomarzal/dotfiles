/**
Hyprland, configured in Lua, with a Spanish keyboard, fuzzel as the launcher, volume keys, screenshots and a key
reference on Super + F1.

Keys are declared in `wayland.windowManager.hyprland.keys`, which other modules extend with their own. Each key becomes
a binding, and those with a description are listed in the reference, so it always matches the bindings. The system
installs Hyprland and its portal, so home-manager only writes the configuration.
*/
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.wayland.windowManager.hyprland;
  lua = lib.generators.mkLuaInline;
  exec = command: ''hl.dsp.exec_cmd("${command}")'';

  screenshot = area:
    pkgs.writeShellScript "screenshot-${area}" (
      if area == "region"
      then ''${lib.getExe pkgs.grim} -g "$(${lib.getExe pkgs.slurp})" - | ${lib.getExe' pkgs.wl-clipboard "wl-copy"}''
      else ''${lib.getExe pkgs.grim} - | ${lib.getExe' pkgs.wl-clipboard "wl-copy"}''
    );

  wpctl = "${lib.getExe' pkgs.wireplumber "wpctl"}";

  described = builtins.filter (key: key.description != null) cfg.keys;
  width = lib.foldl' (n: key: lib.max n (lib.stringLength key.label)) 0 described;
  reference = pkgs.writeShellScript "hyprland-keys" ''
    printf '%s\n' ${lib.escapeShellArgs (map (key: "${key.label}${lib.concatStrings (lib.replicate (width - lib.stringLength key.label) " ")}   ${key.description}") described)} \
      | ${lib.getExe config.programs.fuzzel.package} --dmenu --prompt "Keys: " --width 60 > /dev/null
  '';

  workspaces = lib.range 1 9;
in {
  options.wayland.windowManager.hyprland.keys = lib.mkOption {
    description = "Key bindings, each turned into a binding and, when it has a description, listed in the key reference.";
    default = [];
    type = lib.types.listOf (lib.types.submodule ({config, ...}: {
      options = {
        keys = lib.mkOption {
          type = lib.types.str;
          example = "SUPER + RETURN";
          description = "The keys, as Hyprland names them.";
        };
        dispatcher = lib.mkOption {
          type = lib.types.str;
          example = ''hl.dsp.exec_cmd("ghostty")'';
          description = "The Lua dispatcher the keys run.";
        };
        options = lib.mkOption {
          type = lib.types.attrsOf lib.types.anything;
          default = {};
          example = {repeating = true;};
          description = "Options of the binding, such as `mouse`, `locked` or `repeating`.";
        };
        description = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "What the keys do, shown in the key reference; without one, they are left out of it.";
        };
        label = lib.mkOption {
          type = lib.types.str;
          default = config.keys;
          description = "How the keys are shown in the key reference.";
        };
      };
    }));
  };

  config = {
    programs.fuzzel.enable = true;

    services.hyprpolkitagent.enable = true;

    wayland.windowManager.hyprland = {
      enable = true;
      package = null;
      portalPackage = null;

      keys =
        [
          {
            keys = "SUPER + RETURN";
            dispatcher = exec "ghostty";
            description = "Open the terminal";
          }
          {
            keys = "SUPER + D";
            dispatcher = exec "fuzzel";
            description = "Open the launcher";
          }
          {
            keys = "SUPER + B";
            dispatcher = exec "firefox";
            description = "Open the browser";
          }
          {
            keys = "SUPER + Q";
            dispatcher = "hl.dsp.window.close()";
            description = "Close the window";
          }
          {
            keys = "SUPER + F";
            dispatcher = "hl.dsp.window.fullscreen()";
            description = "Toggle fullscreen";
          }
          {
            keys = "SUPER + V";
            dispatcher = ''hl.dsp.window.float({ action = "toggle" })'';
            description = "Toggle floating";
          }
          {
            keys = "SUPER + F1";
            dispatcher = exec "${reference}";
            description = "Show this list";
          }
          {
            keys = "SUPER + SHIFT + E";
            dispatcher = "hl.dsp.exit()";
            description = "Exit Hyprland";
          }
          {
            keys = "Print";
            dispatcher = exec "${screenshot "screen"}";
            description = "Copy a screenshot";
          }
          {
            keys = "SHIFT + Print";
            dispatcher = exec "${screenshot "region"}";
            description = "Copy a screenshot of a region";
          }
          {
            keys = "SUPER + mouse:272";
            dispatcher = "hl.dsp.window.drag()";
            options.mouse = true;
            description = "Drag the window";
            label = "SUPER + left mouse button";
          }
          {
            keys = "SUPER + mouse:273";
            dispatcher = "hl.dsp.window.resize()";
            options.mouse = true;
            description = "Resize the window";
            label = "SUPER + right mouse button";
          }
          {
            keys = "XF86AudioRaiseVolume";
            dispatcher = exec "${wpctl} set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+";
            options = {
              locked = true;
              repeating = true;
            };
          }
          {
            keys = "XF86AudioLowerVolume";
            dispatcher = exec "${wpctl} set-volume @DEFAULT_AUDIO_SINK@ 5%-";
            options = {
              locked = true;
              repeating = true;
            };
          }
          {
            keys = "XF86AudioMute";
            dispatcher = exec "${wpctl} set-mute @DEFAULT_AUDIO_SINK@ toggle";
            options.locked = true;
          }
        ]
        ++ map (direction: {
          keys = "SUPER + ${direction}";
          dispatcher = ''hl.dsp.focus({ direction = "${direction}" })'';
          description =
            if direction == "left"
            then "Move the focus"
            else null;
          label = "SUPER + arrows";
        }) ["left" "right" "up" "down"]
        ++ map (n: {
          keys = "SUPER + ${toString n}";
          dispatcher = "hl.dsp.focus({ workspace = ${toString n} })";
          description =
            if n == 1
            then "Go to a workspace"
            else null;
          label = "SUPER + 1..9";
        })
        workspaces
        ++ map (n: {
          keys = "SUPER + SHIFT + ${toString n}";
          dispatcher = "hl.dsp.window.move({ workspace = ${toString n} })";
          description =
            if n == 1
            then "Move the window to a workspace"
            else null;
          label = "SUPER + SHIFT + 1..9";
        })
        workspaces;

      settings = {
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
          map (key: {
            _args = [key.keys (lua key.dispatcher)] ++ lib.optional (key.options != {}) key.options;
          })
          cfg.keys;
      };
    };
  };
}
