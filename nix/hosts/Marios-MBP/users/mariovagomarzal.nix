{flake, ...}: {
  home.stateVersion = "25.05";

  # The server, over WireGuard: its address in the tunnel works on any network.
  programs.ssh.settings."marios-server" = {
    HostName = "10.100.0.1";
    User = "mariovagomarzal";
  };

  programs.dotfiles = {
    settings.path = "~/Projects/mariovagomarzal/dotfiles";
    switch.manager = "darwin";
  };

  imports = with flake.modules; [
    bat.home
    calibre.home
    catppuccin.home
    claude-code.home
    cloudflare.home
    codex.home
    delta.home
    dotfiles.home
    direnv.home
    docker.home
    fastfetch.home
    fonts.home
    firefox.home
    fish.home
    ghostty.home
    git.home
    google-chrome.home
    herdr.home
    jujutsu.home
    keepassxc.home
    lazygit.home
    lsd.home
    lua.home
    mpv.home
    neovim.home
    server.home
    obsidian.home
    opencode.home
    packages.home
    podman.home
    ssh.home
    starship.home
    typst.home
    vesktop.home
    vscode.home
    zed.home
    zoxide.home
    ghostty.home-darwin
    calibre.home-darwin
    docker.home-darwin
    podman.home-darwin
    home-manager.home-darwin
    obsidian.home-darwin
    firefox.home-darwin
    google-chrome.home-darwin
    zed.home-darwin
    keepassxc.home-darwin
    typst.home-darwin
    mpv.home-darwin
    vesktop.home-darwin
    looper.home-darwin
  ];
}
