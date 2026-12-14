/**
Git with SSH-signed tags, short aliases and global ignores for macOS and
iCloud files.

Signing uses the key from the `ssh` module, and every public key there can
verify signatures. GitHub is reached over SSH rather than HTTPS.
*/
{
  config,
  lib,
  ...
}: let
  email = "mariovagomarzal@gmail.com";
in {
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "mariovagomarzal";
        inherit email;
      };

      github.user = "mariovagomarzal";

      gpg.format = "ssh";
      gpg.ssh.allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
      # Empty resets the helper list, including the osxkeychain helper that nixpkgs' git sets system-wide: GitHub is
      # reached over SSH, so no HTTPS credentials are stored.
      credential.helper = "";
      user.signingkey = config.programs.ssh.key;

      # All of GitHub, so pushing works in any repository I can write to. Cloning needs the SSH key too.
      url."git@github.com:".insteadOf = "https://github.com/";

      init = {
        defaultBranch = "main";
      };

      # The first push of a new branch creates it on the remote and tracks it.
      push.autoSetupRemote = true;

      color = {
        ui = "auto";
        branch = {
          current = "yellow bold";
          local = "yellow";
          remote = "cyan";
        };
        status = {
          added = "green bold";
          changed = "cyan bold";
          untracked = "red bold";
        };
      };

      merge = {
        log = true;
        conflictstyle = "diff3";
      };

      tag.gpgsign = true;

      alias = {
        "a" = "add";
        "b" = "branch";
        "c" = "commit";
        "cm" = "commit -m";
        "co" = "checkout";
        "d" = "diff";
        "f" = "fetch";
        "g" = "log --graph";
        "l" = "log";
        "m" = "merge";
        "p" = "push";
        "pl" = "pull";
        "r" = "restore";
        "rs" = "restore --staged";
        "rb" = "rebase";
        "s" = "status";
        "t" = "tag";
      };
    };

    ignores = [
      ".DS_Store"
      ".AppleDouble"
      ".LSOverride"

      # Icon must end with two \r
      "Icon\r\r"

      "._*"

      ".DocumentRevisions-V100"
      ".fseventsd"
      ".Spotlight-V100"
      ".TemporaryItems"
      ".Trashes"
      ".VolumeIcon.icns"
      ".com.apple.timemachine.donotpresent"

      ".AppleDB"
      ".AppleDesktop"
      "Network Trash Folder"
      "Temporary Items"
      ".apdisk"

      "*.icloud"
    ];
  };

  # Lets `git verify-tag` and `git log --show-signature` check signatures locally.
  xdg.configFile."git/allowed_signers".text =
    lib.concatMapStrings (key: "${email} namespaces=\"git\" ${key}\n") (lib.attrValues config.programs.ssh.publicKeys);
}
