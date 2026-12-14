/**
Claude Code with a custom status line and no attribution in commits or pull
requests.

The status line runs with Python from home-manager, so it does not depend on a
Python installed on the machine.
*/
{
  lib,
  pkgs,
  ...
}: {
  programs.claude-code = {
    enable = true;

    # Claude Code saves choices such as `/effort` and `/model` to its settings
    # file, so it stays writable; the values declared here are merged into it
    # on every activation.
    mutableSettings = true;

    settings = {
      statusLine = {
        command = "${lib.getExe pkgs.python3} ${./statusline.py}";
        type = "command";
        padding = 0;
      };

      model = "opus";
      thinking.type = "adaptive";

      attribution = {
        commit = "";
        pr = "";
        sessionUrl = false;
      };
    };
  };
}
