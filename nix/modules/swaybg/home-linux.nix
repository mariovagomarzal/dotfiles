/**
swaybg as the wallpaper of the Wayland session, showing the NixOS snowflake in Catppuccin Mocha from the NixOS artwork.

home-manager has no module for it, so a user service runs it with the session.
*/
{
  config,
  lib,
  pkgs,
  ...
}: let
  wallpaper = pkgs.nixos-artwork.wallpapers.catppuccin-mocha.gnomeFilePath;
in {
  systemd.user.services.swaybg = {
    Unit = {
      Description = "Wallpaper of the Wayland session";
      PartOf = [config.wayland.systemd.target];
      After = [config.wayland.systemd.target];
    };
    Service = {
      ExecStart = "${lib.getExe pkgs.swaybg} --mode fill --image ${wallpaper}";
      Restart = "on-failure";
    };
    Install.WantedBy = [config.wayland.systemd.target];
  };
}
