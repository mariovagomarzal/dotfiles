/**
Looper, a tiling window manager steered with the keyboard and a radial wheel, from my own Homebrew tap, with the Fn key
freed for its wheel.

Fn opens the emoji picker by default, which the wheel's trigger would set off too; the picker stays on Ctrl-Cmd-Space.
The `macos` module sets the base value, so it is overridden here and comes back when Looper is removed.
*/
{
  inputs,
  lib,
  ...
}: {
  nix-homebrew.taps."mariovagomarzal/homebrew-tap" = inputs.homebrew-mariovagomarzal;
  homebrew.casks = ["mariovagomarzal/tap/looper"];

  system.defaults.hitoolbox.AppleFnUsageType = lib.mkForce "Do Nothing";
}
