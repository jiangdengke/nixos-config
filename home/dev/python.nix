{ pkgs, ... }:

let
  # 如需内置常用包，可改为 pkgs.python314.withPackages (ps: with ps; [ ipython ... ])。
  py = pkgs.python314;
in
{
  home.packages = with pkgs; [
    py

    uv          # 超快 venv/pip 管理（强烈推荐）
    pipx        # 隔离安装 CLI 工具
    ruff        # 统一负责 Lint、格式化与 import 排序
    pyright     # 语言服务器（VS Code/Neovim LSP 用）
    # 可按需：jupyterlab pre-commit ruff-lsp
  ];

  # 防止误用全局 pip（强烈建议）
  home.sessionVariables.PIP_REQUIRE_VIRTUALENV = "1";

  # 可选：pip 全局配置（例：超时/镜像）
  xdg.configFile."pip/pip.conf".text = ''
    [global]
    timeout = 60
    # index-url = https://pypi.tuna.tsinghua.edu.cn/simple
  '';
}

