# 全桌面 Catppuccin Mocha Teal 统一配色入口（基于 catppuccin/nix）。
{
  catppuccin = {
    enable = true;
    # 显式按需启用各模块，消除 autoEnable 过渡警告，并避免接管手写布局配置。
    autoEnable = false;
    flavor = "mocha";
    accent = "teal";

    bat.enable = true;
    btop.enable = true;
    delta.enable = true;
    eza.enable = true;
    fcitx5 = {
      enable = true;
      # 由 home/fcitx5/classicui.conf 维护完整字号与外观选项，此处仅安装圆角主题包。
      apply = false;
      enableRounded = true;
    };
    fzf.enable = true;
    gtk.icon.enable = true;
    kitty.enable = true;
    kvantum.enable = true;
    mpv.enable = true;
    nvim.enable = true;
    skim.enable = true;
    swaylock.enable = true;
    tmux.enable = true;
    yazi.enable = true;

    # 生成 ~/.config/waybar/catppuccin.css，由自定义 colors-waybar.css 导入。
    waybar = {
      enable = true;
      mode = "createLink";
    };
  };
}
