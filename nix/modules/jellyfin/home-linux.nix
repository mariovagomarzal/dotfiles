/**
The Jellyfin Desktop client on Linux, from nixpkgs.
*/
{pkgs, ...}: {
  home.packages = [pkgs.jellyfin-desktop];
}
