/**
WireGuard's command-line tools, `wg` and `wg-quick`.
*/
{pkgs, ...}: {
  environment.systemPackages = [pkgs.wireguard-tools];
}
