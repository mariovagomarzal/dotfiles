{flake, ...}: {
  home.stateVersion = "26.11";

  programs.dotfiles = {
    settings.path = "~/Projects/mariovagomarzal/dotfiles";
    switch.manager = "home";
  };

  imports = with flake.modules; [
    bat.home
    catppuccin.home
    claude-code.home
    codex.home
    delta.home
    dotfiles.home
    fish.home
    fonts.home
    firefox.home
    ghostty.home
    git.home
    lazygit.home
    lsd.home
    neovim.home
    server.home
    ssh.home
    starship.home
    zoxide.home
    catppuccin.home-linux
    home-manager.home-linux
    hyprland.home-linux
    hyprlock.home-linux
    mako.home-linux
    swaybg.home-linux
    waybar.home-linux
  ];
}
