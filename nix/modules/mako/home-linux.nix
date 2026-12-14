/**
mako for desktop notifications in the Wayland session, in the catppuccin module's colours.
*/
_: {
  services.mako = {
    enable = true;
    settings = {
      border-radius = 8;
      border-size = 2;
      default-timeout = 5000;
      font = "Fira Sans 11";
    };
  };
}
