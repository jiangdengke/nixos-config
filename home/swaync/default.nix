{
  # 禁用 mako，改用 swaync
  services.mako.enable = false;

  # 启用 swaync (Sway Notification Center)，风格与 Waybar / Niri 的 Catppuccin Mocha Teal 保持一致
  services.swaync = {
    enable = true;
    settings = {
      # 隔离外部 GTK 主题干扰，严格采用自定义 style.css
      ignore-gtk-theme = true;
      cssPriority = "user";

      # 图层与位置
      layer = "overlay";
      control-center-layer = "top";
      layer-shell = true;
      positionX = "right";
      positionY = "top";
      timeout = 5;
      timeout-low = 3;
      timeout-critical = 0;

      # 通知中心尺寸与边距（与 Waybar 10px 外边距对齐）
      control-center-margin-top = 8;
      control-center-margin-bottom = 10;
      control-center-margin-right = 10;
      control-center-margin-left = 10;
      control-center-width = 390;
      control-center-height = 600;
      fit-to-screen = false;

      # 浮动通知卡片尺寸与行为
      notification-window-width = 380;
      notification-body-image-height = 120;
      notification-body-image-width = 220;
      notification-2fa-action = true;
      notification-grouping = true;
      relative-timestamps = true;

      # 交互与本地化文案
      keyboard-shortcuts = true;
      image-visibility = "when-available";
      transition-time = 200;
      hide-on-clear = false;
      hide-on-action = true;
      text-empty = "暂无通知";
      script-fail-notify = true;

      # 通知中心组件顺序（mpris 无播放时自动隐藏）
      widgets = [
        "title"
        "dnd"
        "inhibitors"
        "mpris"
        "notifications"
      ];

      widget-config = {
        title = {
          text = "通知中心";
          clear-all-button = true;
          button-text = "清空";
        };
        dnd = {
          text = "勿扰模式";
        };
        inhibitors = {
          text = "应用阻止";
          button-text = "清空";
          clear-all-button = true;
        };
        mpris = {
          autohide = true;
          show-album-art = "always";
          loop-carousel = false;
        };
        notifications = {
          vexpand = true;
        };
      };
    };
    style = builtins.readFile ./style.css;
  };
}
