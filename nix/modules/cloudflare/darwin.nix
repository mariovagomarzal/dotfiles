/**
Installs the Cloudflare One Client, formerly WARP, as a Homebrew cask.

It provides encrypted 1.1.1.1 DNS and the WARP tunnel, and is the device client for Cloudflare Zero Trust.
*/
_: {
  homebrew.casks = ["cloudflare-warp"];
}
