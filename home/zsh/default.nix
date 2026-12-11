# ==================== ZSH Shell 主配置文件（Zim 框架 + Starship）====================
# ZSH (Z Shell) 配置，使用 Zim 框架管理补全/高亮插件，搭配 Starship 圆角胶囊提示符
# Zim 特点：模块化、可定制、极速启动（比 Oh My Zsh 快 10 倍）
# 文件位置：~/.config/home-manager/home/zsh/default.nix

{
  config,
  pkgs,
  lib,
  ...
}:

let
  pins = builtins.fromJSON (builtins.readFile ./zim-sources.json);
  modules = lib.mapAttrs (
    name: pin:
    pkgs.fetchFromGitHub {
      owner = "zimfw";
      repo = name;
      inherit (pin) rev hash;
    }
  ) pins;
  zimrc = pkgs.replaceVars ./zimrc (
    modules
    // {
      syntaxHighlighting = "${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting";
      autosuggestions = "${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions";
      historySubstringSearch = "${pkgs.zsh-history-substring-search}/share/zsh-history-substring-search";
    }
  );
in
{
  imports = [ ./starship.nix ];
  # ==================== ZSH、Zoxide 与 FZF 配置 ====================
  programs = {
    zsh = {
      # 启用 ZSH
      enable = true;

      # ==================== Zsh 环境设置 ====================
      # Zim 配置目录（使用绝对路径）
      dotDir = "${config.xdg.configHome}/zsh";

      # 禁用 home-manager 自动调用 compinit
      # 让 Zim 的 completion 模块来处理
      enableCompletion = false;

      # 新机器安装阶段先不要在 tty1 自动进入 Niri，避免图形会话异常时直接黑屏。
      # 登录后可手动执行 `niri-session` 排查或启动桌面。
      profileExtra = "";

      # ==================== 命令历史配置 ====================
      # ZSH 的命令历史功能
      history = {
        # 内存中保存的历史命令数量
        size = 10000;

        # 历史文件保存位置
        path = "${config.xdg.dataHome}/zsh/history";

        # 忽略重复的命令
        ignoreDups = true;

        # 不记录以空格开头的命令
        ignoreSpace = true;

        # 多个 ZSH 会话共享历史记录
        share = true;

        # 历史文件满时优先删除重复项
        expireDuplicatesFirst = true;

        # 扩展历史格式（保存时间戳）
        extended = true;

        # 写入历史文件的命令数量
        save = 10000;
      };

      # ==================== Shell 别名配置 ====================
      shellAliases = {
        # ===== 文件操作别名 =====
        ls = "eza";
        l = "eza -l --icons --git";
        la = "eza -la --icons --git";
        lt = "eza -T --icons --git-ignore";
        cat = "bat";

        # ===== 系统操作别名 =====
        # 在配置仓库根目录执行；Home Manager 随 NixOS 一起更新。
        update = "sudo nixos-rebuild switch --flake .";
        hmupdate = "sudo nixos-rebuild switch --flake .";

        # ===== Git 快捷别名 =====
        g = "git";
        ga = "git add";
        gc = "git commit";
        gs = "git status";
        gd = "git diff";
        gp = "git push";
        gl = "git pull";
        glog = "git log --oneline --decorate --graph";

        # ===== 快速导航别名 =====
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";

        # ===== 配置文件编辑别名 =====
        # 主 .zshrc 由 Home Manager 只读管理，此处编辑本机可写覆盖文件。
        zshrc = "$EDITOR ${config.xdg.configHome}/zsh/local.zsh";
        nixconf = "$EDITOR ./flake.nix";
      };

      # ==================== Zim 配置加载 ====================
      # 加载 Zim 框架和自定义配置
      initContent =
        builtins.replaceStrings
          [ "@zimfw@" "@zimrc@" "@zimHome@" ]
          [ "${pkgs.zimfw}/zimfw.zsh" "${zimrc}" "${config.xdg.cacheHome}/zim/${builtins.baseNameOf zimrc}" ]
          (builtins.readFile ./zshrc-zim.zsh);

      # ==================== 环境变量配置 ====================
      # EDITOR 由 home/nvim/default.nix 设置，VISUAL 由 home/default.nix 设置。
      sessionVariables = {
        PAGER = "less -R";
        MANPAGER = "sh -c 'col -bx | bat -l man -p'";
      };
    };

    # Zoxide 与 FZF 的 Zsh 初始化放在 zshrc-zim.zsh 中 Zim 之后执行，
    # 确保 compinit 已就绪且快捷键不被 Zim input 模块覆盖。
    zoxide = {
      enable = true;
      enableZshIntegration = false;
    };

    fzf = {
      enable = true;
      enableZshIntegration = false;
      defaultCommand = "fd --type f --hidden --follow --exclude .git";
      # 文件预览只挂在 Ctrl+T，避免 Ctrl+R 搜索命令历史或 fcd 选目录时 bat 报文件不存在。
      fileWidget = {
        command = "fd --type f --hidden --follow --exclude .git";
        options = [
          "--preview 'bat --style=numbers --color=always --line-range :500 {}'"
          "--preview-window=right:60%:wrap"
        ];
      };
      # 配色由 home/theme.nix 的 catppuccin.fzf 通过 FZF_DEFAULT_OPTS_FILE 注入。
      defaultOptions = [
        "--height 40%"
        "--layout=reverse"
        "--border"
        "--inline-info"
      ];
    };
  };

  # ==================== Zim 配置部署 ====================
  # Zim 只读取 Nix store 中的模块；初始化缓存随配置路径隔离。
  home.file.".config/zsh/.zimrc".source = zimrc;

  # ==================== 仅补充未在其他模块声明的工具 ====================
  # eza、bat、ripgrep、jq 已在 home/programs/common.nix 启用。
  home.packages = with pkgs; [
    fd # find 替代品
  ];
}

# ==================== ZSH 使用提示 ====================
# Starship 提示符配置见 home/zsh/starship.nix（Catppuccin Mocha Teal/Blue/Lavender 圆角胶囊）。
#
# Zim 维护：修改 zim-sources.json 的版本与哈希后重新构建。
# 模块位于只读 Nix store；不要使用 zimfw update/upgrade 修改它们。
# zimfw info 可查看已加载模块。
#
# 快捷键：
#   Ctrl+R - 模糊搜索历史命令
#   Ctrl+T - 模糊搜索文件
#   上/下箭头 - 搜索匹配当前输入的历史命令
#   右箭头 - 接受自动建议
#
# 常用命令：
#   l      - 列出文件（长格式）
#   la     - 列出所有文件
#   lt     - 树形显示目录
#   fcd    - 模糊查找并进入目录
#   fvim   - 模糊查找并编辑文件
