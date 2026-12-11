{ pkgs, ... }:

{
  fonts = {
    enableDefaultPackages = true;
    fontconfig = {
      enable = true;
      # 1080p LCD 亚像素抗锯齿与轻度微调渲染，提升中文与小字号锐度
      subpixel = {
        rgba = "rgb";
        lcdfilter = "default";
      };
      hinting = {
        enable = true;
        style = "slight";
        autohint = false;
      };
      defaultFonts = {
        monospace = [
          "Maple Mono NF CN"
          "CaskaydiaCove Nerd Font Mono"
          "MesloLGL Nerd Font"
          "MesloLGL Nerd Font Mono"
          "JetBrainsMono Nerd Font"
          "JetBrains Mono"
        ];
        sansSerif = [
          "Inter"
          "Noto Sans CJK SC"
          "WenQuanYi Zen Hei"
        ];
        serif = [
          "Noto Serif CJK SC"
          "WenQuanYi Zen Hei"
        ];
      };
    };
    packages = with pkgs; [
      inter
      maple-mono.NF-CN
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
      jetbrains-mono
      nerd-fonts.caskaydia-cove # CaskaydiaCove (Cascadia Code) Nerd Font - HyDE 风格
      nerd-fonts.jetbrains-mono
      nerd-fonts.meslo-lg
      wqy_microhei
      wqy_zenhei
      source-han-serif
      font-adobe-75dpi
      noto-fonts-color-emoji
    ];
  };
}
