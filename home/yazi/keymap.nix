{
  mgr = {
    prepend_keymap = [
      # gf：跳到 NixOS 配置仓库
      {
        on = [
          "g"
          "f"
        ];
        run = "cd ~/nixos-config";
      }
      # ydv：直接调用 yt-dlp 下载视频
      {
        on = [
          "y"
          "d"
          "v"
        ];
        run = "shell --interactive --orphan 'yt-dlp -ic '";
      }
      # yy：显式描述复制行为，方便 README 中引用
      {
        on = [
          "y"
          "y"
        ];
        run = "yank";
        desc = "Yank selected files (copy)";
      }
      # yda：yt-dlp 下载音频并转 MP3
      {
        on = [
          "y"
          "d"
          "a"
        ];
        run = "shell --interactive --orphan 'yt-dlp -x --audio-format mp3 '";
      }
      # 官方插件快捷键：缩放预览 / 最大化预览 / 按首字母跳转
      {
        on = "=";
        run = "plugin zoom 1";
        desc = "Zoom in preview";
      }
      {
        on = "-";
        run = "plugin zoom -1";
        desc = "Zoom out preview";
      }
      {
        on = "T";
        run = "plugin toggle-pane max-preview";
        desc = "Maximize or restore preview";
      }
      {
        on = "F";
        run = "plugin jump-to-char";
        desc = "Jump to file by starting character";
      }
    ];
  };
}
