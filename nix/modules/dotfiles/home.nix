/**
The `dotfiles` command, with its configuration and shell integration, under
the shorter name `dt` too.

The settings are written to `$XDG_CONFIG_HOME/dotfiles/config.toml`. The shell
integration is what makes `dotfiles cd` change the shell's directory.
`switch.manager` makes `dotfiles switch` apply the machine with that tool instead
of finding it from the machine, for a home-manager home on NixOS, for example.
*/
{flake, ...}: {
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.dotfiles;
  toml = pkgs.formats.toml {};
  integration = shell: "${lib.getExe cfg.package} shell ${shell}${lib.optionalString (cfg.alias != null) " --alias ${cfg.alias}"}";
in {
  options.programs.dotfiles = {
    enable = lib.mkEnableOption "the dotfiles command";

    package = lib.mkOption {
      type = lib.types.package;
      default = flake.packages.${pkgs.stdenv.hostPlatform.system}.dotfiles;
      defaultText = lib.literalExpression "dotfiles.packages.\${system}.dotfiles";
      description = "The dotfiles command, built from this repository.";
    };

    settings = lib.mkOption {
      inherit (toml) type;
      default = {};
      example = {
        path = "~/Projects/mariovagomarzal/dotfiles";
        agent = "codex";
      };
      description = "Configuration written to `$XDG_CONFIG_HOME/dotfiles/config.toml`.";
    };

    switch.manager = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum ["darwin" "nixos" "home"]);
      default = null;
      example = "home";
      description = "The tool `dotfiles switch` applies this machine with: nix-darwin, NixOS or home-manager.";
    };

    alias = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "dt";
      description = "A shorter name for the command, with the same subcommands and completions.";
    };
  };

  config = lib.mkMerge [
    {
      programs.dotfiles = {
        enable = lib.mkDefault true;
        alias = lib.mkDefault "dt";
      };
    }

    (lib.mkIf cfg.enable {
      home.packages = [cfg.package];

      programs.dotfiles.settings = lib.mkIf (cfg.switch.manager != null) {
        switch.manager = cfg.switch.manager;
      };

      xdg.configFile."dotfiles/config.toml" = lib.mkIf (cfg.settings != {}) {
        source = toml.generate "dotfiles-config.toml" cfg.settings;
      };

      programs.fish.interactiveShellInit = "${integration "fish"} | source";
      programs.bash.initExtra = ''eval "$(${integration "bash"})"'';
      programs.zsh.initContent = ''eval "$(${integration "zsh"})"'';
    })
  ];
}
