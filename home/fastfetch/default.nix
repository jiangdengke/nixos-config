{ pkgs, ... }:

{
  programs.fastfetch = {
    enable = true;
    package = pkgs.fastfetch;

    settings = {
      logo = {
        source = "nixos";
        type = "auto";
        padding = {
          top = 1;
          left = 2;
          right = 4;
        };
        color = {
          "1" = "#94e2d5"; # Catppuccin Mocha Teal
          "2" = "#89b4fa"; # Catppuccin Mocha Blue
        };
      };

      display = {
        separator = " ";
        key.width = 14;
        percent.type = 9;
      };

      modules = [
        {
          type = "title";
          color = {
            user = "#94e2d5";
            at = "#6c7086";
            host = "#89b4fa";
          };
        }
        {
          type = "custom";
          format = "{#38;2;88;91;112}─────────────────────────────────────────";
        }
        {
          type = "os";
          key = "╭─  OS";
          keyColor = "#94e2d5";
          format = "{2} {12}";
        }
        {
          type = "kernel";
          key = "├─  Kernel";
          keyColor = "#94e2d5";
          format = "{2}";
        }
        {
          type = "packages";
          key = "├─  Pkgs";
          keyColor = "#94e2d5";
        }
        {
          type = "uptime";
          key = "╰─  Uptime";
          keyColor = "#94e2d5";
        }
        "break"
        {
          type = "wm";
          key = "╭─  WM";
          keyColor = "#cba6f7";
          format = "{2}";
        }
        {
          type = "terminal";
          key = "├─  Term";
          keyColor = "#cba6f7";
        }
        {
          type = "shell";
          key = "├─  Shell";
          keyColor = "#cba6f7";
        }
        {
          type = "terminalfont";
          key = "├─  Font";
          keyColor = "#cba6f7";
          format = "{2}";
        }
        {
          type = "display";
          key = "╰─ 󰍹 Display";
          keyColor = "#cba6f7";
          compactType = "original";
        }
        "break"
        {
          type = "cpu";
          key = "╭─  CPU";
          keyColor = "#89b4fa";
          format = "{1} @ {7}";
        }
        {
          type = "gpu";
          key = "├─ 󰢮 GPU";
          keyColor = "#89b4fa";
          format = "{2}";
        }
        {
          type = "memory";
          key = "├─ 󰍛 Memory";
          keyColor = "#a6e3a1";
        }
        {
          type = "disk";
          key = "├─ 󰋊 Disk";
          keyColor = "#a6e3a1";
          folders = [ "/" ];
        }
        {
          type = "battery";
          key = "├─ 󰁹 Battery";
          keyColor = "#f9e2af";
          format = "{4} [{5}]";
        }
        {
          type = "localip";
          key = "╰─ 󰩟 LocalIP";
          keyColor = "#74c7ec";
          compact = true;
        }
        "break"
        {
          type = "colors";
          paddingLeft = 3;
          symbol = "circle";
        }
      ];
    };
  };
}
