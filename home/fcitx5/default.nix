{ pkgs, ... }:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      # Wayland 原生前端（text-input-v3）：自动导出 XMODIFIERS/SDL/GLFW，不强设 GTK/QT_IM_MODULE。
      waylandFrontend = true;
      addons = [
        pkgs.fcitx5-rime
        pkgs.fcitx5-table-extra
        pkgs.qt6Packages.fcitx5-chinese-addons
        pkgs.fcitx5-pinyin-moegirl
        pkgs.fcitx5-pinyin-zhwiki
      ];
    };
  };
  home.file = {
    ".config/fcitx5/conf/classicui.conf" = {
      source = ./classicui.conf;
      onChange = ''
        ${pkgs.procps}/bin/pkill fcitx5 || true
      '';
    };
    ".config/fcitx5/profile" = {
      source = ./profile;
      onChange = ''
        ${pkgs.procps}/bin/pkill fcitx5 || true
      '';
    };
    ".local/share/fcitx5/themes/macOS-dark" = {
      source = ./macOS-dark;
      recursive = true;
    };
    ".local/share/fcitx5/themes/macOS-dark-png" = {
      source = ./macOS-dark-png;
      recursive = true;
    };
  };
}
