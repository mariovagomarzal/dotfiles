/**
hyprlock to lock the Hyprland session with Super + L, in the catppuccin module's theme.

Unlocking checks the password through PAM, so the system needs a `hyprlock` PAM service.
*/
{
  config,
  lib,
  ...
}: {
  programs.hyprlock.enable = true;

  wayland.windowManager.hyprland.keys = [
    {
      keys = "SUPER + L";
      dispatcher = ''hl.dsp.exec_cmd("${lib.getExe config.programs.hyprlock.package}")'';
      description = "Lock the screen";
    }
  ];
}
