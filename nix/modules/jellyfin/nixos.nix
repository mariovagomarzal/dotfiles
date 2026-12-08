/**
The Jellyfin server on NixOS, through its system module, reachable from other devices on the network.
*/
_: {
  services.jellyfin = {
    enable = true;
    openFirewall = true;
  };
}
