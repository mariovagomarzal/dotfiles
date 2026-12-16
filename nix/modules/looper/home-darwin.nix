/**
Looper's configuration: every window floating, placed from the wheel like Loop did, with a workspace per digit, started
at login.

Looper tiles windows by default; a rule for every new window makes them float instead. A window tiles only when it is
toggled to it, and the bindings of the default config that rearrange tiled windows are left out but the toggle between
tiles and an accordion. The modifier with Enter opens a Ghostty window, as Super with Enter does on Hyprland. The wheel,
on Fn, places the window under the pointer like Loop's radial menu: a half towards each side, a quarter towards each
corner and the whole screen in the center, or a centered 60% of it with a click. Loop cycled a side through its half,
third and two thirds; Looper has no cycles, so the third and the two thirds are a left and a right click instead of the
release. Its accent is the catppuccin one.

Workspaces are not persistent, so an empty one disappears when left: three-finger swipes go through the workspaces in
use, and the menu bar lists only those. With the modifier held, they go through the windows of an accordion instead.

Looper takes a key missing from its config file from its built-in values, not from its default config, which leave it
without bindings or persistent workspaces. So the parts of the default config that differ from the built-in values are
written out here, and the rest is left to them.

The config file is read-only. Applying the configuration reloads it in a running Looper, with the command line tool the
cask installs, so a Mac managed by home-manager alone gets the file but no reload.
*/
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}: let
  toml = pkgs.formats.toml {};

  # The main modifier of the default config is either Option key; the right one types symbols on a Spanish keyboard, so
  # only the left one is taken.
  mod = "lalt";

  workspaces = map toString (lib.range 0 9);

  bindPerWorkspace = prefix: command:
    lib.listToAttrs (map (ws: lib.nameValuePair "${prefix}${lib.toLower ws}" "${command} ${ws}") workspaces);

  # Places the window the wheel opened over. `place` takes presets for the sides and whole percentages for the rest.
  place = placement: "place --window-id wheel ${placement}";
  cycle = half: third: twoThirds: {
    release = place half;
    left-click = place third;
    right-click = place twoThirds;
  };

  # A new window when Ghostty is running; otherwise Ghostty starts, which opens its first one.
  openTerminal = lib.concatStringsSep " " [
    "exec-and-forget osascript"
    "-e 'if application \"Ghostty\" is running then'"
    "-e 'tell application \"Ghostty\" to new window'"
    "-e 'end if'"
    "-e 'tell application \"Ghostty\" to activate'"
  ];

  inherit (config.catppuccin) accent flavor sources;
  palette = (lib.importJSON "${sources.palette}/palette.json").${flavor}.colors;

  settings = {
    # Version 1 would make the workspaces of the bindings persistent.
    config-version = 2;
    start-at-login = true;
    on-focused-monitor-changed = ["move-mouse monitor-lazy-center"];

    on-window-detected = [
      {
        "if" = "true";
        run = "layout floating";
      }
    ];

    # The space Loop left around placed windows.
    gaps = {
      inner.horizontal = 8;
      inner.vertical = 8;
      outer = lib.genAttrs ["left" "right" "top" "bottom"] (_: 8);
    };

    mode.main.binding =
      {
        "${mod}-f" = "layout floating tiling";
        "${mod}-comma" = "layout tiles accordion";
        "${mod}-tab" = "workspace-back-and-forth";
        "${mod}-shift-tab" = "move-node-to-monitor --wrap-around next";
        "${mod}-shift-semicolon" = "mode service";
      }
      // lib.optionalAttrs config.programs.ghostty.enable {
        "${mod}-enter" = openTerminal;
      }
      // bindPerWorkspace "${mod}-" "workspace"
      // bindPerWorkspace "${mod}-shift-" "move-node-to-workspace";

    # Swiping left brings what is on the right, like the swipes between macOS spaces.
    mode.main.gesture = {
      swipe-3-left = "workspace --wrap-around next";
      swipe-3-right = "workspace --wrap-around prev";
      "${mod}-swipe-3-left" = "test %{window-layout} = h_accordion && focus right";
      "${mod}-swipe-3-right" = "test %{window-layout} = h_accordion && focus left";
      "${mod}-swipe-3-up" = "test %{window-layout} = v_accordion && focus down";
      "${mod}-swipe-3-down" = "test %{window-layout} = v_accordion && focus up";
    };

    mode.service.binding = {
      esc = ["reload-config" "mode main"];
      backspace = ["close-all-windows-but-current" "mode main"];
    };

    wheel =
      {
        thickness = 20;
        preview-border-width = 2;
        profiles.default.actions = {
          center = {
            release = place "maximize";
            left-click = place "rect 20 20 60 60";
          };
          left = cycle "left-half" "left-third" "left-two-thirds";
          right = cycle "right-half" "right-third" "right-two-thirds";
          up = cycle "top-half" "rect 0 0 100 33" "rect 0 0 100 67";
          down = cycle "bottom-half" "rect 0 67 100 33" "rect 0 33 100 67";
          up-left = place "top-left-quarter";
          up-right = place "top-right-quarter";
          down-left = place "bottom-left-quarter";
          down-right = place "bottom-right-quarter";
        };
      }
      // lib.optionalAttrs config.catppuccin.enable {
        accent-color = palette.${accent}.hex;
      };
  };
in {
  xdg.configFile."looper/looper.toml".source = toml.generate "looper.toml" settings;

  home.activation.looperReloadConfig = lib.mkIf (osConfig != null) (
    lib.hm.dag.entryAfter ["linkGeneration"] ''
      if /usr/bin/pgrep -xq Looper; then
        run ${osConfig.homebrew.prefix}/bin/looper reload-config || warnEcho "Looper could not reload its config"
      fi
    ''
  );
}
