/**
Herdr, a multiplexer for coding agents in the terminal, without the first-run
setup, and its desktop app with its settings.

The desktop app runs its terminals in the herdr-core that nixpkgs builds into
it, so home-manager's separate herdr-core is left off. The app saves its zoom
and the changes made in its settings screen to `settings.json`, so the file
stays writable and the declared settings are merged into it on every activation.

The terminal multiplexer takes its colours from the terminal, so it follows the
catppuccin theme of Ghostty. The desktop app uses Ghostty's font and its own
catppuccin theme.
*/
{
  config,
  lib,
  ...
}: {
  imports = [
    ./catppuccin.nix
  ];

  programs.herdr = {
    enable = true;

    settings = {
      onboarding = false;
      theme.name = "terminal";
    };

    core.enable = false;

    desktop = {
      enable = true;
      mutableSettings = true;

      settings = lib.filterAttrs (_: value: value != null) {
        # Ghostty takes fallback fonts after the first one; the app takes one.
        font = lib.findFirst (_: true) null (lib.toList (config.programs.ghostty.settings.font-family or []));
        font_size = 12;
        font_ligatures = true;
        telemetry = false;
      };
    };
  };
}
