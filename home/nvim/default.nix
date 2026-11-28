{ pkgs, ... }:

{
  # ==================== Neovim 编辑器配置 ====================
  # 使用 Home Manager 的 Neovim 模块来管理 Neovim 配置
  programs.neovim = {
    # 启用 Neovim
    enable = true;

    # 将 Neovim 设置为系统默认编辑器
    # 设置后 EDITOR 和 VISUAL 环境变量会指向 nvim
    defaultEditor = true;

    # 创建 vi 命令别名指向 nvim
    # 这样输入 vi 时实际会启动 nvim
    viAlias = true;

    # 创建 vim 命令别名指向 nvim
    # 这样输入 vim 时实际会启动 nvim
    vimAlias = true;

    # 使用未经包装的 Neovim 包
    # unwrapped 版本允许我们自己管理插件和配置
    package = pkgs.neovim-unwrapped;

    # 不使用 Ruby / Python3 远程插件宿主，避免引入多余运行时闭包。
    withRuby = false;
    withPython3 = false;

    # ==================== 额外工具包 ====================
    # 仅保留 Neovim 专用的 LSP 与插件编译依赖；
    # Go/Python/PHP/Node/格式化器与常用 CLI 已由 modules/packages.nix、home/dev/ 与 home/programs/ 注入 PATH。
    extraPackages = with pkgs; [
      # 插件编译与网络依赖（Treesitter 解析器等）
      gcc
      gnumake
      curl

      # Neovim 专用语言服务器与格式化器
      lua-language-server
      marksman
      nil
      shfmt
      typescript
      typescript-language-server
    ];
  };

  # ==================== XDG 基础目录规范 ====================
  # 启用 XDG 目录支持（~/.config、~/.local/share 等）
  # 这是 Linux 下的标准配置目录结构
  xdg.enable = true;

  # 逐文件链接配置；遇到未受管理的不同内容时由 Home Manager 报错，
  # 不删除用户目录。首次迁移请按 README 保留原配置。
  xdg.configFile."nvim" = {
    source = ./nvim;
    recursive = true;
  };
}
