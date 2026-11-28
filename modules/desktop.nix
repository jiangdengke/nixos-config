{ pkgs, ... }:

{
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
    config = {
      common.default = [
        "gnome"
        "gtk"
      ];
      niri = {
        default = [ "gnome" "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      };
    };
  };

  # 音频服务（PipeWire + WirePlumber + PulseAudio 兼容层）
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Home Manager 启用 swaylock 时需系统层注册 PAM，否则锁屏后无法解锁。
  security.pam.services.swaylock = { };

  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  services.libinput.enable = true;
  services.udisks2.enable = true;

  # LocalSend 的接收与发现需要 TCP/UDP 53317。
  programs.localsend = {
    enable = true;
    openFirewall = true;
  };
}
