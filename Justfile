# 常用 NixOS 运维与检查入口（进入 `nix develop` 后即可直接使用 `just`）。
set shell := ["bash", "-euo", "pipefail", "-c"]

host := `uname -n`

# 列出全部可用任务
default:
    @just --list

# 格式化所有 Nix 文件
fmt:
    nix fmt .

# 运行静态检查（需在 `nix develop` 环境中执行；跳过自动生成的 hardware-configuration.nix）
lint:
    deadnix --fail flake.nix modules home hosts/*/default.nix
    statix check . -i 'hosts/*/hardware-configuration.nix'

# 仅求值主机顶层 derivation，快速暴露语法与选项错误（如 `just eval t480`）
eval target=host:
    nix eval ".#nixosConfigurations.{{ target }}.config.system.build.toplevel.drvPath" --raw --show-trace

# 一次求值全部主机配置
eval-all:
    just eval nixos
    just eval t480

# 执行完整 flake 检查
check:
    nix flake check

# 构建系统闭包但不切换当前运行环境
build target=host:
    nix build ".#nixosConfigurations.{{ target }}.config.system.build.toplevel" --no-link

# 临时激活配置以供验证（重启后回退）
test target=host:
    sudo nixos-rebuild test --flake ".#{{ target }}"

# 持久切换系统与 Home Manager 配置
switch target=host:
    sudo nixos-rebuild switch --flake ".#{{ target }}"

# 更新全部 flake 输入
up:
    nix flake update

# 更新单个 flake 输入，例如 `just upp nixpkgs`
upp input:
    nix flake update "{{ input }}"

# 查看系统历史 generation
history:
    nix profile history --profile /nix/var/nix/profiles/system

# 清理 7 天前的旧构建垃圾
gc:
    sudo nix-collect-garbage --delete-older-than 7d
