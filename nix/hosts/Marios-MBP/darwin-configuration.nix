{flake, ...}: {
  system.stateVersion = 6;

  nixpkgs.hostPlatform = "aarch64-darwin";

  networking = {
    hostName = "Marios-MBP";
    computerName = "Mario's MacBook Pro";
  };

  system.defaults.smb = {
    NetBIOSName = "Marios-MBP";
    ServerDescription = "Marios-MBP";
  };

  users.users = {
    "mariovagomarzal" = {
      uid = 501;
      home = "/Users/mariovagomarzal";
      description = "Mario Vago Marzal";
    };
  };

  system.primaryUser = "mariovagomarzal";

  imports = with flake.modules; [
    homebrew.darwin
    calibre.darwin
    cloudflare.darwin
    eduvpn.darwin
    firefox.darwin
    ghostty.darwin
    godot.darwin
    jellyfin.darwin
    google-chrome.darwin
    obsidian.darwin
    macos.darwin
    mpv.darwin
    home-manager.darwin
    nix-settings.darwin
    fish.darwin
    keepassxc.darwin
    linearmouse.darwin
    looper.darwin
    sops.darwin
    steam.darwin
    tailscale.darwin
    telegram.darwin
    vesktop.darwin
    wireguard.darwin
    xcode.darwin
    packages.darwin
  ];
}
