# Starship 终端胶囊提示符（Catppuccin Mocha Teal / Blue / Lavender 配色由 home/theme.nix 注入）。
{ lib, ... }:

{
  programs.starship = {
    enable = true;
    # 交由 home/zsh/zshrc-zim.zsh 在 Zim 初始化之后手动加载，避免与 Zim 冲突
    enableZshIntegration = false;

    settings = {
      add_newline = true;
      format = lib.concatStrings [
        "[](fg:teal)"
        "$os"
        "$directory"
        "[](fg:surface0) "
        "$git_branch"
        "$git_status"
        "$nix_shell"
        "$golang"
        "$python"
        "$php"
        "$nodejs"
        "$cmd_duration"
        "$line_break"
        "$jobs"
        "$character"
      ];

      os = {
        disabled = false;
        style = "bg:teal fg:crust bold";
        format = "[$symbol ]($style)";
        symbols = {
          NixOS = "";
          Linux = "";
          Macos = "";
        };
      };

      directory = {
        style = "bg:surface0 fg:text bold";
        format = "[ $path]($style)[$read_only](bg:surface0 fg:red)";
        truncation_length = 3;
        truncation_symbol = "…/";
        read_only = " 󰌾";
        substitutions = {
          "Documents" = "󰈙 ";
          "Downloads" = " ";
          "Music" = "󰝚 ";
          "Pictures" = " ";
        };
      };

      git_branch = {
        symbol = "󰘬";
        style = "bg:surface0 fg:lavender bold";
        format = "[](fg:lavender)[$symbol ](bg:lavender fg:crust)[ $branch]($style)[](fg:surface0) ";
      };

      git_status = {
        style = "bg:surface0 fg:peach bold";
        format = "([](fg:surface0)[$all_status$ahead_behind]($style)[](fg:surface0) )";
        conflicted = "=";
        ahead = "⇡$count";
        behind = "⇣$count";
        diverged = "⇕⇡$ahead_count⇣$behind_count";
        untracked = "?$count";
        stashed = "≡";
        modified = "!$count";
        staged = "+$count";
        renamed = "»$count";
        deleted = "✘$count";
      };

      nix_shell = {
        symbol = "";
        style = "bg:surface0 fg:sky";
        format = "[](fg:sky)[$symbol ](bg:sky fg:crust)[ $name]($style)[](fg:surface0) ";
      };

      golang = {
        symbol = "";
        style = "bg:surface0 fg:sapphire";
        format = "[](fg:sapphire)[$symbol ](bg:sapphire fg:crust)[ $version]($style)[](fg:surface0) ";
      };

      python = {
        symbol = "";
        style = "bg:surface0 fg:yellow";
        format = "[](fg:yellow)[$symbol ](bg:yellow fg:crust)[ $version( \\($virtualenv\\))]($style)[](fg:surface0) ";
      };

      php = {
        symbol = "";
        style = "bg:surface0 fg:mauve";
        format = "[](fg:mauve)[$symbol ](bg:mauve fg:crust)[ $version]($style)[](fg:surface0) ";
      };

      nodejs = {
        symbol = "";
        style = "bg:surface0 fg:green";
        format = "[](fg:green)[$symbol ](bg:green fg:crust)[ $version]($style)[](fg:surface0) ";
      };

      cmd_duration = {
        min_time = 2000;
        style = "bg:surface0 fg:peach";
        format = "[](fg:peach)[󱎫 ](bg:peach fg:crust)[ $duration]($style)[](fg:surface0) ";
      };

      jobs = {
        symbol = "✦";
        style = "bold blue";
        format = "[$symbol$number ]($style)";
      };

      character = {
        success_symbol = "[❯](bold teal)";
        error_symbol = "[❯](bold red)";
        vimcmd_symbol = "[❮](bold lavender)";
      };
    };
  };
}
