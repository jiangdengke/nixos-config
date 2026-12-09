{
  # 核心系统配置
  nix = {
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      auto-optimise-store = true;
      # 国内多二进制缓存互为备份，官方 cache.nixos.org 兜底（均使用官方签名，沿用默认信任密钥）。
      substituters = [
        "https://mirrors.ustc.edu.cn/nix-channels/store"
        "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
        "https://mirror.sjtu.edu.cn/nix-channels/store"
        "https://cache.nixos.org/"
      ];
      # 缩短连接与卡顿超时并采用温和并发，避免高并发打断笔记本 Wi-Fi 连接。
      connect-timeout = 10;
      stalled-download-timeout = 60;
      download-attempts = 5;
      http-connections = 16;
      max-substitution-jobs = 8;
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  nixpkgs.config.allowUnfree = true;
}
