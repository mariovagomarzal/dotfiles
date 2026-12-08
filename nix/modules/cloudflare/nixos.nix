/**
The Cloudflare One Client, formerly WARP, on NixOS, through its system module, which runs the daemon for every user of
the machine.
*/
_: {
  services.cloudflare-warp.enable = true;
}
