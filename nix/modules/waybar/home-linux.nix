/**
Waybar as the top bar of the Wayland session, with a launcher button, the workspaces, the window title, the system's
load, the network, the volume, the tray and the clock. Its colours come from the catppuccin module's palette.
*/
{
  config,
  lib,
  pkgs,
  ...
}: {
  programs.waybar = {
    enable = true;
    systemd.enable = true;

    settings.main = {
      layer = "top";
      position = "top";
      height = 30;
      spacing = 6;

      modules-left = ["custom/launcher" "hyprland/workspaces" "hyprland/window"];
      modules-right = ["cpu" "memory" "network" "wireplumber" "tray" "clock"];

      "custom/launcher" = {
        format = "";
        tooltip = false;
        on-click = lib.getExe config.programs.fuzzel.package;
      };

      "hyprland/window".max-length = 60;

      cpu.format = " {usage}%";
      memory.format = "󰍛 {percentage}%";

      network = {
        format-ethernet = "󰈀 {ipaddr}";
        format-wifi = " {essid}";
        format-disconnected = "󰈂 offline";
        tooltip-format = "{ifname}: {ipaddr}/{cidr}";
      };

      wireplumber = {
        format = "{icon} {volume}%";
        format-muted = "󰝟 muted";
        format-icons = ["" "" ""];
        on-click = "${lib.getExe' pkgs.wireplumber "wpctl"} set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };

      tray.spacing = 8;

      clock = {
        format = "{:%a %d %b  %H:%M}";
        tooltip-format = "<tt>{calendar}</tt>";
      };
    };

    style = ''
      * {
        font-family: "FiraCode Nerd Font";
        font-size: 13px;
        border: none;
        border-radius: 0;
        min-height: 0;
      }

      window#waybar {
        background-color: @base;
        color: @text;
      }

      #custom-launcher {
        color: @accent;
        font-size: 16px;
        padding: 0 12px;
      }

      #workspaces button {
        color: @subtext0;
        padding: 0 6px;
      }

      #workspaces button.active {
        color: @base;
        background-color: @accent;
        border-radius: 6px;
      }

      #window {
        color: @subtext1;
      }

      #cpu, #memory, #network, #wireplumber, #tray, #clock {
        padding: 0 10px;
        margin: 4px 0;
        background-color: @surface0;
        border-radius: 6px;
      }

      #clock {
        color: @accent;
        margin-right: 6px;
      }
    '';
  };
}
