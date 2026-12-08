{ pkgs, ... }:

let
  # 如需自定义扩展或 php.ini，可改为 pkgs.php84.buildEnv { extensions = ...; extraConfig = ...; }。
  php = pkgs.php84;
in
{
  home = {
    packages = with pkgs; [
      php
      php84Packages.composer # Composer 包管理器
      phpactor # PHP 语言服务器（LSP）
      # nodePackages.intelephense  # 备选 LSP（功能更强，但需要许可证）

      # 代码质量工具
      php84Packages.phpstan # 静态分析，与 PHP 8.4 使用同一包集
      # php-cs-fixer         # 代码格式化（可选，nixpkgs 中可能没有）
      # phpmd                # 代码质量检测（可选）

      # 调试工具（如果需要）
      # php84Packages.xdebug
    ];

    # 可选：PHP 相关环境变量
    sessionVariables = {
      # Composer 全局安装路径
      COMPOSER_HOME = "$HOME/.config/composer";
    };

    # 将 Composer 全局 bin 目录加入 PATH
    sessionPath = [ "$HOME/.config/composer/vendor/bin" ];
  };

  # 可选：Composer 配置
  xdg.configFile."composer/config.json".text = builtins.toJSON {
    # 配置 Composer 镜像（如果需要）
    # repositories = [
    #   {
    #     type = "composer";
    #     url = "https://mirrors.aliyun.com/composer/";
    #   }
    # ];
  };
}
