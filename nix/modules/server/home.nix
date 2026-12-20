/**
The `server` command of the home server, which works with its repository and the server from anywhere.

The command and its options come from the server's repository, which is private, so Nix reads it with the GitHub token
of each machine (see `nix-settings`).
*/
{inputs, ...}: {
  imports = [inputs.marios-server.modules.server.home];
}
