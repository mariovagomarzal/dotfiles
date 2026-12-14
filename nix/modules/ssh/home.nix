/**
SSH client configuration for GitHub, and this person's public keys, one for each place a private key lives.

GitHub is reached with the key in `programs.ssh.key`: by default the machine's own `~/.ssh/id_ed25519`, created on the
machine without a passphrase and kept out of this repository. A module that serves the private key from an agent points
the option at the public key instead. Other modules, such as `git`, read the key and the public keys from here.
*/
{
  config,
  lib,
  ...
}: let
  cfg = config.programs.ssh;
in {
  options.programs.ssh = {
    key = lib.mkOption {
      type = lib.types.str;
      default = "${config.home.homeDirectory}/.ssh/id_ed25519";
      description = "Absolute path to the key used for GitHub: a private key, or a public key whose private half an agent serves.";
    };

    publicKeys = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {};
      description = "This person's public keys, named after where each private key lives.";
    };
  };

  config.programs.ssh = {
    enable = true;
    enableDefaultConfig = false;

    settings."github.com" = {
      identityFile = cfg.key;
      identitiesOnly = true;
    };

    publicKeys = {
      keepassxc = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIO/707M6eyzrXPQjJTSYzKksHy35vGXsmO5FtPamb4aG mariovagomarzal@gmail.com";
      marios-server = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMrULFIRGQcnCf+8UaM30KNvx4Nw6Z5cPD6IxeCkI2XR mariovagomarzal@marios-server";
    };
  };
}
