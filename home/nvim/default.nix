# 轻量 Neovim 默认编辑器配置（不再托管 lazy.nvim 与大段 Lua 插件目录；
# 配色由 home/theme.nix 的 catppuccin.nvim 统一管理）。
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withRuby = false;
    withPython3 = false;
  };
}
