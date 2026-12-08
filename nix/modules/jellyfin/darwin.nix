/**
Installs the Jellyfin server and the Jellyfin Desktop client as Homebrew casks.

The server runs from its menu bar app while it is open, and is set up through its web interface.
*/
_: {
  homebrew.casks = [
    "jellyfin"
    "jellyfin-media-player"
  ];
}
