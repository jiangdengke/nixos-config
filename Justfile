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

# 更新 Kettu 版本与哈希（省略版本自动查最新 release，例如 `just update-kettu` 或 `just update-kettu 0.1.63`）
update-kettu version="":
    #!/usr/bin/env bash
    set -euo pipefail
    ver="{{ version }}"
    if [[ -z "$ver" ]]; then
      ver="$(curl -fsSL https://api.github.com/repos/KettuAI/Kettu/releases/latest | jq -r '.tag_name')"
    fi
    ver="${ver#v}"
    current="$(sed -nE 's/^[[:space:]]*version = "([^"]+)";/\1/p' home/kettu.nix | head -n1)"
    if [[ "$ver" == "$current" ]]; then
      echo "Kettu 已是最新版本 v${ver}，无需更新。"
      exit 0
    fi
    url="https://github.com/KettuAI/Kettu/releases/download/v${ver}/Kettu-x86_64.AppImage"
    echo "正在拉取 Kettu v${ver} 并计算 Nix SRI 哈希..."
    hash="$(nix store prefetch-file --json "$url" | jq -r '.hash')"
    sed -i -E \
      -e "s|^([[:space:]]*version = \")[^\"]+(\";)|\1${ver}\2|" \
      -e "s|^([[:space:]]*hash = \")[^\"]+(\";)|\1${hash}\2|" \
      home/kettu.nix
    echo "已更新 home/kettu.nix: v${current} -> v${ver} (${hash})"
    echo "接下来执行 'just switch' 切换配置，再从托盘彻底退出并重启 Kettu。"

# 更新 Antigravity CLI（agy）版本、下载地址与哈希（读取 Google 官方 linux_amd64 manifest）
update-agy:
    #!/usr/bin/env bash
    set -euo pipefail
    manifest_url="https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/linux_amd64.json"
    manifest="$(curl -fsSL "$manifest_url")"
    ver="$(jq -er '.version' <<<"$manifest")"
    url="$(jq -er '.url' <<<"$manifest")"
    sha512_hex="$(jq -er '.sha512' <<<"$manifest")"
    current="$(sed -nE 's/^[[:space:]]*version = "([^"]+)";/\1/p' home/antigravity-cli.nix | head -n1)"
    if [[ "$ver" == "$current" ]]; then
      echo "Antigravity CLI 已是最新版本 ${ver}，无需更新。"
      exit 0
    fi
    hash="$(nix hash convert --hash-algo sha512 --to sri "$sha512_hex")"
    sed -i -E \
      -e "s|^([[:space:]]*version = \")[^\"]+(\";)|\1${ver}\2|" \
      -e "s|^([[:space:]]*url = \")[^\"]+(\";)|\1${url}\2|" \
      -e "s|^([[:space:]]*hash = \")[^\"]+(\";)|\1${hash}\2|" \
      home/antigravity-cli.nix
    echo "已更新 home/antigravity-cli.nix: ${current} -> ${ver} (${hash})"
    echo "接下来执行 'just switch' 切换配置。"

# 更新 Codex CLI 版本与哈希（省略版本自动查最新 rust-v* 稳定 release，例如 `just update-codex` 或 `just update-codex 0.177.4`）
update-codex version="":
    #!/usr/bin/env bash
    set -euo pipefail
    asset="codex-x86_64-unknown-linux-musl.zst"
    ver="{{ version }}"
    release=""
    if [[ -z "$ver" ]]; then
      latest="$(curl -fsSL https://api.github.com/repos/openai/codex/releases/latest)"
      if jq -e '.tag_name | startswith("rust-v")' >/dev/null <<<"$latest"; then
        release="$latest"
      else
        release="$(curl -fsSL 'https://api.github.com/repos/openai/codex/releases?per_page=50' \
          | jq -ec 'first(.[] | select((.draft | not) and (.prerelease | not) and (.tag_name | startswith("rust-v"))))')"
      fi
      ver="$(jq -er '.tag_name' <<<"$release")"
    fi
    ver="${ver#rust-v}"
    ver="${ver#v}"
    current="$(sed -nE 's/^[[:space:]]*version = "([^"]+)";/\1/p' home/codex.nix | head -n1)"
    if [[ "$ver" == "$current" ]]; then
      echo "Codex CLI 已是最新版本 ${ver}，无需更新。"
      exit 0
    fi
    if [[ -z "$release" ]]; then
      release="$(curl -fsSL "https://api.github.com/repos/openai/codex/releases/tags/rust-v${ver}" 2>/dev/null || echo '{}')"
    fi
    url="https://github.com/openai/codex/releases/download/rust-v${ver}/${asset}"
    digest="$(jq -r --arg asset "$asset" '.assets[]? | select(.name == $asset) | .digest // empty' <<<"$release" | head -n1)"
    if [[ "$digest" == sha256:* ]]; then
      hash="$(nix hash convert --hash-algo sha256 --to sri "${digest#sha256:}")"
    else
      echo "正在拉取 Codex CLI ${ver} 并计算 Nix SRI 哈希..."
      hash="$(nix store prefetch-file --json "$url" | jq -r '.hash')"
    fi
    sed -i -E \
      -e "s|^([[:space:]]*version = \")[^\"]+(\";)|\1${ver}\2|" \
      -e "s|^([[:space:]]*hash = \")[^\"]+(\";)|\1${hash}\2|" \
      home/codex.nix
    echo "已更新 home/codex.nix: ${current} -> ${ver} (${hash})"
    echo "接下来执行 'just switch' 切换配置。"

# 查看系统历史 generation
history:
    nix profile history --profile /nix/var/nix/profiles/system

# 清理 7 天前的旧构建垃圾
gc:
    sudo nix-collect-garbage --delete-older-than 7d
