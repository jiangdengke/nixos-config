# nixos-config

[![Nix Flake Check](https://github.com/jiangdengke/nixos-config/actions/workflows/flake-check.yml/badge.svg)](https://github.com/jiangdengke/nixos-config/actions/workflows/flake-check.yml)

个人多主机 NixOS 配置，基于 **Flakes + Niri + Home Manager**，全桌面采用 **Catppuccin Mocha Teal** 统一配色。

## 主机清单

所有主机共用用户 `jdk` 与统一的 `home/` 用户环境（`home.stateVersion = "25.05"`）：

| Flake 输出 | 设备 | 显卡与硬件 | 磁盘与电源策略 | 登录 / 触控板 / 代理 | `system.stateVersion` |
| --- | --- | --- | --- | --- | --- |
| `.#nixos` | 台式机 | NVIDIA（含 Niri 显存池限制与 `nvtop`） | Btrfs 三子卷（`zstd` + 按月 `autoScrub`） | TTY1 自动登录 · 禁用触控板 · 启用 DAE | `25.05` |
| `.#t480` | ThinkPad T480 | Intel UHD 620 + `nixos-hardware`（`throttled` / 小红点） | Btrfs / ext4 均可 · 合盖休眠 · TLP 双电池 75%–80% · `fwupd` | `greetd + tuigreet` 登录 · 启用触控板 · SSH 公钥 + Tailscale · 启用 Mihomo | `26.11` |

> 日常升级 `flake.lock` 依赖时，不需要也不应修改已安装主机的 `stateVersion`。

## 目录结构

```text
flake.nix                        # Flake 输入、formatter、devShell 与多主机装配（mkHost）
Justfile                         # fmt / lint / eval / eval-all / test / switch / up 运维入口
.github/workflows/
  flake-check.yml                # push / PR 自动执行 deadnix、statix 与双主机求值
  update-flake-lock.yml          # 手动触发云端更新 flake.lock 并校验后自动提交
hosts/
  nixos/                         # 台式机主机配置与硬件配置
  t480/                          # ThinkPad T480 主机配置与硬件配置
modules/
  default.nix                    # 通用系统模块入口
  nix.nix                        # Flakes、国内多镜像回退、超时调优、去重与每周 GC
  boot.nix / power.nix           # systemd-boot、ZRAM(zstd)+sysctl、journald 限额与 smartd
  desktop.nix                    # PipeWire、RTKit、swaylock PAM、Portal、默认终端、蓝牙与 LocalSend
  nvidia-gpu.nix / intel-gpu.nix # 显卡模块（由各主机按需导入）
  greetd.nix                     # 轻量 greetd + tuigreet 登录界面（自动拉起 niri-session）
  dae/default.nix                # 可选 DAE 服务（运行时读取 /etc/dae/config.dae）
  mihomo/default.nix             # 可选 Mihomo TUN 服务（运行时读取 /etc/mihomo/config.yaml）
home/
  default.nix                    # 通用环境、XDG、PATH 与模块入口
  theme.nix                      # Catppuccin Mocha Teal 统一配色入口（catppuccin/nix）
  desktop.nix                    # 图形应用与 Wayland 会话组件（Niri / Waybar / Rofi / SwayNC / Fcitx5 / Kitty）
  dev/                           # Go、Python、PHP 工具链
  programs/                      # CLI 工具、Git/Delta、SSH 与 Syncthing
  nvim/ / zsh/ / yazi/           # 轻量默认 Neovim、Zsh（Zim+zoxide+fzf）与 Yazi（声明式插件）
```

## 新机器安装

以下流程同时适用于 `.#t480` 与 `.#nixos`（默认以 ThinkPad T480 为例）。

### 1. 联网与可选局域网代理

使用官方 NixOS ISO 启动后确认网络可用（无线网络运行 `nmtui`），切入 root Shell：

```bash
sudo -i
```

如果 GitHub 或非自由软件官网（VS Code、微信、飞书等）直连较慢，建议**同时**为当前 Shell 和后台 `nix-daemon` 注入局域网代理（仅 `export https_proxy` 对 `nixos-install` 后台下载不生效）：

```bash
PROXY="http://192.168.x.x:7890"
export http_proxy="$PROXY" https_proxy="$PROXY" all_proxy="$PROXY"

mkdir -p /run/systemd/system/nix-daemon.service.d
cat > /run/systemd/system/nix-daemon.service.d/proxy.conf << EOF
[Service]
Environment="http_proxy=$PROXY"
Environment="https_proxy=$PROXY"
Environment="all_proxy=$PROXY"
EOF
systemctl daemon-reload
systemctl restart nix-daemon
```

### 2. 分区、格式化与挂载

配置使用 UEFI + `systemd-boot` 并默认启用 `zramSwap`。以下示例为 NVMe + Btrfs 三子卷（会清空目标磁盘，SATA 磁盘通常为 `/dev/sda1`、`/dev/sda2`）；`.#t480` 也直接兼容普通 ext4 分区。

```bash
DISK=/dev/nvme0n1
EFI_PART=/dev/nvme0n1p1
ROOT_PART=/dev/nvme0n1p2

parted --script "$DISK" mklabel gpt \
  mkpart ESP fat32 1MiB 1025MiB \
  set 1 esp on \
  mkpart primary btrfs 1025MiB 100%

mkfs.fat -F 32 -n BOOT "$EFI_PART"
mkfs.btrfs -f -L NIXOS "$ROOT_PART"

mount /dev/disk/by-label/NIXOS /mnt
btrfs subvolume create /mnt/root
btrfs subvolume create /mnt/home
btrfs subvolume create /mnt/nix
umount /mnt

mount -o subvol=root,compress=zstd,noatime /dev/disk/by-label/NIXOS /mnt
mkdir -p /mnt/{home,nix,boot}
mount -o subvol=home,compress=zstd,noatime /dev/disk/by-label/NIXOS /mnt/home
mount -o subvol=nix,compress=zstd,noatime /dev/disk/by-label/NIXOS /mnt/nix
mount /dev/disk/by-label/BOOT /mnt/boot
```

### 3. 克隆仓库并生成真实硬件配置

```bash
cd /mnt
git clone https://github.com/jiangdengke/nixos-config.git nixos-config
cd nixos-config

# 按目标主机覆盖 hardware-configuration.nix（台式机把 t480 换成 nixos）
nixos-generate-config --root /mnt --show-hardware-config > hosts/t480/hardware-configuration.nix
```

- 按目标主机先安装对应的代理私有配置（`.#nixos` 用 `dae`，`.#t480` 用 `mihomo`）：
  ```bash
  # .#nixos
  install -Dm600 /path/to/private/config.dae /mnt/etc/dae/config.dae
  # .#t480
  install -Dm600 /path/to/private/config.yaml /mnt/etc/mihomo/config.yaml
  ```
- 如果在 T480 上使用了上面的 Btrfs 三子卷，可按需取消 `hosts/t480/default.nix` 中的 Btrfs 压缩与 `autoScrub` 注释。

### 4. 注入安装期国内镜像并安装

`modules/nix.nix` 中的国内镜像要等安装完成重启后才生效。装机阶段请在当前 root Shell 中设置 `NIX_CONFIG`（不要用普通 `sudo nixos-install`，否则环境变量会被清除）：

```bash
export NIX_CONFIG="
experimental-features = nix-command flakes
substituters = https://mirrors.ustc.edu.cn/nix-channels/store https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store https://mirror.sjtu.edu.cn/nix-channels/store https://cache.nixos.org/
connect-timeout = 15
stalled-download-timeout = 90
download-attempts = 5
http-connections = 8
max-substitution-jobs = 4
"

nixos-install --flake '.#t480'   # 台式机改为 '.#nixos'
nixos-enter --root /mnt -c 'passwd jdk'
reboot
```

> 若中途因网络波动中断，直接重新执行 `nixos-install --flake '.#t480'` 即可，已下载进 `/mnt/nix/store` 的包会自动复用。仓库中的 `flake.lock` 已由云端工作流更新并验证，装机时一般无需再执行 `nix flake update`。

### 5. 首次进入桌面与硬件收尾

- ThinkPad T480（`.#t480`）：开机会直接进入 `greetd + tuigreet` 终端风登录界面，输完密码自动拉起 `niri-session`。
- 台式机（`.#nixos`）：在 TTY1 自动登录后手动执行 `niri-session`。

Waybar、Polkit、Fcitx5（Wayland 原生前端）与 swaybg-random（仅在 `~/Pictures/Wallpapers` 存在时运行）均由 systemd 用户服务自动管理；XWayland Satellite 由 Niri 按需拉起。

ThinkPad T480 首次开机后，建议检查一次 BIOS 与 Thunderbolt 控制器固件更新：

```bash
fwupdmgr refresh && fwupdmgr get-updates
```

## 日常运维与 CI

在仓库根目录执行（新增文件需先 `git add` 才能被 Flake 识别）。运行 `nix develop` 可进入包含 `just`、`nixfmt`、`nil`、`statix` 与 `deadnix` 的开发环境：

| 命令 | 说明 |
| --- | --- |
| `just fmt` | 使用 `nixfmt` 格式化所有 Nix 文件 |
| `just lint` | 运行 `deadnix` 与 `statix` 静态检查 |
| `just eval-all` | 分别求值 `nixos` 与 `t480` 主机配置 |
| `just test t480` | 临时激活配置验证（省略主机名默认当前主机） |
| `just switch t480` | 持久切换系统与 Home Manager 配置 |
| `just up` / `just upp nixpkgs` | 更新全部或单个 Flake 输入 |
| `just update-kettu` | 自动拉取最新（或指定）Kettu Release 并回写 `home/kettu.nix` 哈希 |

- **Zsh 快捷别名**：在仓库根目录执行 `update` / `hmupdate` 会按本机主机名自动调用 `sudo nixos-rebuild switch --flake .`；`nixconf` 编辑 `flake.nix`，`zshrc` 编辑本机可写的 `~/.config/zsh/local.zsh`。
- **GitHub Actions**：
  - 每次 `push` / PR 自动触发 `Nix Flake Check`（`deadnix` + `statix` + 双主机求值）；
  - 无本地 Nix 时可在 GitHub Actions 手动运行 `Update Flake Lock`，云端执行 `nix flake update` 并验证全部通过后自动提交最新 `flake.lock`。

## 私有文件与注意事项

以下本机私有配置不由 Git 跟踪，按需在目标机器创建：

- **代理私有配置**：`.#nixos` 使用 `/etc/dae/config.dae`，`.#t480` 使用 `/etc/mihomo/config.yaml`（权限均为 `600`，由 systemd `LoadCredential` 读取，不进入 Nix store；修改后需 `sudo systemctl restart dae` / `mihomo` 生效）。若 `.#t480` 的 Mihomo 开启了 TUN FakeIP 模式，需在 `/etc/mihomo/config.yaml` 的 `dns.fake-ip-filter` 中排除 `+.tailscale.com`、`+.tailscale.io`、`+.ts.net`（并在 `rules` 顶部对这三个后缀设为 `DIRECT`），避免 `tailscaled` 解析到 FakeIP 后走物理路由黑洞。
- **本机 Shell 与 API 凭据**：`~/.config/zsh/local.zsh`（权限 `600`，按需设置 `ANTHROPIC_*` / `OPENAI_*` 等环境变量）；本机私有 SSH 主机配置统一放 `~/.ssh/config.local`（权限 `600`，由 `~/.ssh/config` 自动 `Include`，不入库也不与 Home Manager 冲突）：
  ```bash
  install -d -m700 "$HOME/.config/zsh"
  install -m600 /dev/null "$HOME/.config/zsh/local.zsh"
  ```
- **已暂停的桌面包**：QQ 与 Chrome 当前在 `home/apps.nix` 与 `modules/default.nix` 中保持注释停用，`modules/desktop-packages.nix` 保留源覆盖模板供后续按需恢复。
- **Zim 与 Yazi**：Zim 框架与插件源码哈希锁定在 `home/zsh/zim-sources.json`，不在启动时联网；Yazi 插件通过 `pkgs.yaziPlugins` 声明式管理。
- **Neovim**：保留轻量默认 Neovim（`defaultEditor`、`vi`/`vim` 别名与 `catppuccin.nvim` 配色），不再托管繁琐的插件配置目录。
