{
  # Kitty 终端模拟器配置
  # Kitty 是一个功能强大、GPU 加速的终端模拟器
  programs.kitty = {
    # 启用 Kitty 终端
    enable = true;

    # 禁用 shell 集成（避免与 Zim 的 completion 模块冲突）
    shellIntegration.enableZshIntegration = false;

    # Kitty 详细配置选项
    settings = {
      # ==================== 字体配置 ====================
      # 与本机 Mac Kitty 保持一致：Maple Mono NF CN（圆润、手写斜体、内置中文与 Nerd Font 图标）
      font_family = "Maple Mono NF CN";
      bold_font = "auto";
      italic_font = "auto";
      bold_italic_font = "auto";

      # 1080p 屏幕舒适字号，115% 行高，光标处自动拆开连字方便阅读编辑
      font_size = 13;
      modify_font = "cell_height 115%";
      disable_ligatures = "cursor";

      # ==================== 光标配置 ====================
      # 光标形状：block（方块）、beam（竖线）、underline（下划线）
      cursor_shape = "block";

      # 光标闪烁间隔（0 表示不闪烁，单位：秒）
      cursor_blink_interval = 0;

      # 光标轨迹效果（与本机 Mac Kitty 一致）
      cursor_trail = 3;
      cursor_trail_decay = "0.1 0.4";
      cursor_trail_start_threshold = 2;

      # ==================== 滚动配置 ====================
      # 回滚缓冲区行数（保存的历史记录行数）
      scrollback_lines = 10000;

      # ==================== 窗口配置 ====================
      # 窗口内边距宽度（调整为更紧凑的 5px）
      window_padding_width = 5;

      # 记住窗口大小（关闭后重新打开时恢复窗口大小）
      remember_window_size = true;

      # 初始窗口宽度（单位：像素）
      initial_window_width = 640;

      # 初始窗口高度（单位：像素）
      initial_window_height = 400;

      # ==================== 背景透明度与模糊配置 ====================
      # 背景不透明度（已开启 Niri 26.04 原生毛玻璃模糊，0.82 兼顾磨砂通透感与文字清晰度）
      background_opacity = "0.82";

      # 启用背景模糊（通过 Wayland ext-background-effect 原生向 Niri 26.04 请求毛玻璃模糊）
      background_blur = 1;

      # 允许动态调整背景透明度（支持 SIGUSR1 热重载透明度及运行期动态微调）
      dynamic_background_opacity = true;

      # ==================== 选择与复制配置 ====================
      # 选中文本时自动复制到剪贴板
      copy_on_select = true;

      # ==================== 窗口装饰配置 ====================
      # 隐藏客户端窗口装饰，完全交给 Niri 圆角与焦点框绘制
      hide_window_decorations = true;

      # ==================== 性能优化配置 ====================
      # 重绘延迟（单位：毫秒，值越小越流畅但 CPU 占用越高）
      repaint_delay = 10;

      # 输入延迟（单位：毫秒，用于批处理输入以提高性能）
      input_delay = 3;

      # 同步到显示器刷新率（减少画面撕裂）
      sync_to_monitor = true;

      # ==================== 标签页配置 ====================
      # 标签栏位置：top（顶部）、bottom（底部）
      tab_bar_edge = "bottom";

      # 标签栏样式：fade（淡入淡出）、slant（倾斜）、separator（分隔符）、powerline（电力线）
      tab_bar_style = "powerline";

      # Powerline 标签栏的样式：angled（有角度）、slanted（倾斜）、round（圆形）
      tab_powerline_style = "slanted";

      # ==================== 鼠标配置 ====================
      # 鼠标不活动多久后隐藏（单位：秒，0 表示不隐藏）
      mouse_hide_wait = "3.0";

      # URL 链接的颜色（Catppuccin Mocha Blue）
      url_color = "#89b4fa";

      # URL 下划线样式：none（无）、straight（直线）、double（双线）、curly（波浪线）、dotted（点线）、dashed（虚线）
      url_style = "curly";

      # ==================== 响铃配置 ====================
      # 是否启用音频响铃（终端响铃时发出声音）
      enable_audio_bell = false;

      # 视觉响铃持续时间（单位：秒，0 表示禁用视觉响铃）
      visual_bell_duration = "0.0";

      # ==================== 剪贴板配置 ====================
      # 剪贴板控制权限
      # write-clipboard：允许写入系统剪贴板
      # write-primary：允许写入主选择区（Linux X11）
      # read-clipboard：允许读取系统剪贴板
      # read-primary：允许读取主选择区
      clipboard_control = "write-clipboard write-primary read-clipboard read-primary";

      # ==================== 窗口关闭确认 ====================
      # 关闭窗口时是否需要确认（0 = 不确认，直接关闭）
      confirm_os_window_close = 0;
    };
  };
}
