# nixos-config

个人 NixOS 配置，使用 Niri 和 Home Manager。当前提供两套 flake 主机输出：

- `nixos`：台式机（NVIDIA 显卡、Btrfs 三子卷、可选 DAE、TTY1 自动登录）
- `t480`：ThinkPad T480（Intel UHD 620 核显、`nixos-hardware` 硬件调优、合盖休眠、TLP 双电池保护与 `fwupd`）

两套主机共用用户 `jdk` 与统一的 `home/` 用户环境。

## 配置结构

```text
flake.nix                       # 输入、格式化器、devShell 与多主机输出（nixos / t480）
Justfile                        # 常用 fmt / lint / eval / test / switch / up 运维入口
.github/workflows/
  flake-check.yml               # GitHub Actions 静态检查与多主机求值 CI
  update-flake-lock.yml         # 手动触发云端更新 flake.lock 并验证双主机求值
hosts/
  nixos/                        # 台式机主机配置与硬件配置
  t480/                         # ThinkPad T480 主机配置与占位硬件配置
modules/
  default.nix                   # 通用系统模块入口
  home-manager.nix              # Home Manager 通用集成设置
  users.nix                     # 系统级 Shell 设置
  desktop.nix                   # PipeWire 音频、swaylock PAM、Portal、默认终端、蓝牙与 LocalSend
  nix.nix                       # Flakes、缓存、存储自动去重与每周 GC
  boot.nix / power.nix          # 引导、ZRAM/sysctl 调优、journald 限额与 smartd
  nvidia-gpu.nix / intel-gpu.nix # 显卡模块（由各主机按需导入）
  dae/default.nix               # 可选 DAE 服务，读取运行时私有配置
home/
  default.nix                   # 通用环境、PATH 和模块入口
  theme.nix                     # Catppuccin Mocha Teal 统一配色入口（catppuccin/nix）
  desktop.nix                   # 图形应用与桌面组件入口
  dev/                          # Go、Python、PHP
  programs/                     # 通用工具、剪贴板脚本与 Git/Delta
  nvim/ / zsh/ / yazi/          # 编辑器、Shell 和文件管理器（含声明式 Yazi 插件）
  waybar/                       # 状态栏配置与样式
```

`flake.nix` 负责装配；主机配置决定账户、GPU 和 DAE 服务；`modules/` 提供通用系统设置；`home/` 管理用户环境。用户名只在主机配置中定义，Home Manager 从系统账户继承用户名与主目录。

台式机（`hosts/nixos`）与共享 `home/` 的 `stateVersion` 保持首次安装时的 `25.05`；全新安装的 ThinkPad T480（`hosts/t480`）系统 `stateVersion` 使用 `26.11`。日常更新依赖不需要修改已装机器的 `stateVersion`。

## 从旧配置迁移

### DAE 私有配置

DAE 现在读取 `/etc/dae/config.dae`，不再把仓库中的配置复制到 Nix store。本地旧文件 `modules/dae/config.dae` 保留在磁盘上，但已退出 Git 跟踪并被忽略；新克隆的仓库不包含它。

在已有 NixOS 机器上，首次切换前执行：

```bash
sudo install -Dm600 modules/dae/config.dae /etc/dae/config.dae
```

如果配置来自其他私有位置，将源路径替换为实际位置。不要使用 `builtins.readFile` 或 Nix 路径字面量引用这份文件。

不需要 DAE 时，移除 `hosts/nixos/default.nix` 中的 `../../modules/dae` 导入。之后不需要准备 DAE 配置。

### API 凭据与账户密码

Zsh 从 `${ZDOTDIR}/local.zsh` 加载本机设置；当前路径是 `~/.config/zsh/local.zsh`。该文件不由 Home Manager 管理，也不应放入仓库：

```bash
install -d -m700 "$HOME/.config/zsh"
touch "$HOME/.config/zsh/local.zsh"
chmod 600 "$HOME/.config/zsh/local.zsh"
```

在此文件中按需设置 `ANTHROPIC_BASE_URL`、`ANTHROPIC_AUTH_TOKEN`、`OPENAI_BASE_URL` 和 `OPENAI_API_KEY`。仓库不提供这些值。

硬编码的 API 凭据和账户初始密码已从当前配置移除。现有账户密码不会因此自动改变；需要时在目标机器执行 `passwd` 和 `sudo passwd root`。

旧凭据仍可能存在于 Git 历史及旧的 Nix store 路径中。此次重构不重写历史；曾提交的 API 凭据需要在提供方轮换。

## 新机器安装

### 1. 启动安装介质

用 Ventoy 启动官方 NixOS ISO，先确认网络可用。有线网络通常直接插网线；无线网络可以使用：

```bash
nmtui
```

如果 GitHub 无法访问，先准备可用代理或镜像，再获取仓库与 flake 输入。

### 2. 分区和格式化

配置使用 UEFI、`systemd-boot` 和 `btrfs`，已启用 `zramSwap`。下列命令会清空所选磁盘；先确认磁盘及分区路径。

示例使用 NVMe。SATA 磁盘的分区路径通常是 `/dev/sda1`、`/dev/sda2`。

```bash
sudo -i

DISK=/dev/nvme0n1
EFI_PART=/dev/nvme0n1p1
ROOT_PART=/dev/nvme0n1p2

parted --script "$DISK" mklabel gpt \
  mkpart ESP fat32 1MiB 1025MiB \
  set 1 esp on \
  mkpart primary btrfs 1025MiB 100%

mkfs.fat -F 32 -n BOOT "$EFI_PART"
mkfs.btrfs -f -L NIXOS "$ROOT_PART"
```

### 3. 挂载文件系统

```bash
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

### 4. 获取配置

```bash
cd /mnt
git clone https://github.com/jiangdengke/nixos-config.git nixos-config
cd nixos-config
```

### 5. 替换硬件配置

按目标主机（`nixos` 或 `t480`）覆盖对应的 `hardware-configuration.nix`：

```bash
# 以 ThinkPad T480 为例（台式机把 t480 换成 nixos）：
nixos-generate-config --root /mnt --show-hardware-config > /mnt/nixos-config/hosts/t480/hardware-configuration.nix
```

仓库中的 UUID 或占位磁盘配置必须替换为当前机器的真实配置。

- 台式机（`hosts/nixos/default.nix`）：启用 NVIDIA、Btrfs 三子卷、DAE 与 TTY1 自动登录，禁用触控板。
- ThinkPad T480（`hosts/t480/default.nix`）：启用 Intel 核显、`nixos-hardware` 的 `lenovo-thinkpad-t480`（含 `throttled` 与小红点）、合盖休眠、TLP 双电池 75%–80% 阈值与 `fwupd`；默认不启用 DAE 且不硬编码 Btrfs 子卷，ext4 与 Btrfs 均可直接安装。

### 6. 准备 DAE 配置

如果目标主机启用了 `../../modules/dae` 导入（`nixos` 默认启用，`t480` 默认注释），从私有位置安装配置；替换下面的源路径：

```bash
install -Dm600 /path/to/private/config.dae /mnt/etc/dae/config.dae
```

如果未启用 DAE 导入，跳过此步。

### 7. 更新锁文件、安装并设置用户密码

如果安装环境尚未启用 flakes：

```bash
export NIX_CONFIG="experimental-features = nix-command flakes"
```

若 `flake.lock` 尚未包含最新输入（如 `catppuccin`、`nixos-hardware`），安装前先更新一次锁文件，再按主机名安装（`t480` 或 `nixos`）并设置用户密码：

```bash
nix flake update
nixos-install --flake '.#t480'   # 台式机改为 '.#nixos'
nixos-enter --root /mnt -c 'passwd jdk'
reboot
```

`nixos-install` 默认会提示设置 root 密码。仓库不再提供预设账户密码。ThinkPad T480 首次进入系统后，建议执行 `fwupdmgr refresh && fwupdmgr get-updates` 检查 BIOS 与 Thunderbolt 控制器固件更新。

### 8. 启动桌面

台式机（`nixos`）会在 TTY1 自动登录 `jdk`，ThinkPad T480（`t480`）需在 TTY1 输入账号密码登录。登录后执行：

```bash
niri-session
```

当前没有配置自动启动 Niri。Waybar、Polkit、Fcitx5（Wayland 原生前端）、cliphist 与 swaybg-random 均随图形会话的 systemd 用户服务启动（swaybg-random 仅在 `~/Pictures/Wallpapers` 存在时运行）。XWayland Satellite 由 Niri 25.08 按需启动，不再额外运行用户服务。

Zim 框架由锁定的 nixpkgs 提供，模块版本与哈希记录在 `home/zsh/zim-sources.json`。首次登录只在用户缓存目录生成初始化文件，无需克隆 `~/zimfw`，也不在 Shell 启动时下载模块。Zsh 已集成 `zoxide`、`fzf`（`Ctrl+R` / `Ctrl+T` / `Alt+C`）与 Yazi 的 `y` 目录同步包装函数。

## 从旧配置迁移 Neovim

Neovim 改为 Home Manager 逐文件管理，不再删除整个配置目录。旧版本留下的普通文件若与新版本不同，首次切换会报文件冲突；先备份再切换。以下命令只移动配置目录，不删除插件数据：

```bash
config_root="${XDG_CONFIG_HOME:-$HOME/.config}"
state_root="${XDG_STATE_HOME:-$HOME/.local/state}/nvim"
if [ -d "$config_root/nvim" ] && [ ! -L "$config_root/nvim" ]; then
  mkdir -p "$state_root"
  # 保留旧配置中由 :Lazy update 更新过的锁文件。
  if [ -f "$config_root/nvim/lazy-lock.json" ] && [ ! -e "$state_root/lazy-lock.json" ]; then
    cp "$config_root/nvim/lazy-lock.json" "$state_root/lazy-lock.json"
  fi
  backup_dir=$(mktemp -d "$config_root/nvim-before-nix.XXXXXX")
  mv "$config_root/nvim" "$backup_dir/nvim"
  printf 'Neovim 配置已保留在 %s/nvim\n' "$backup_dir"
fi
```

此后修改仓库的 `home/nvim/nvim/` 并重新构建。Lazy 的可写锁文件位于 `$XDG_STATE_HOME/nvim/lazy-lock.json`（默认 `~/.local/state/nvim/lazy-lock.json`），不会被切换覆盖。语言服务器由 Nix 提供，通过 Neovim 0.11 内置 LSP 启用，不再通过 Mason 重复安装；`K` 保留 5 行快速上移，LSP Hover 绑定在 `gh`。配色使用 `catppuccin/nvim`（Mocha），首次切换后在 Neovim 中执行 `:Lazy sync` 拉取主题插件。

## 主题、系统服务与桌面软件源覆盖

全桌面通过 `catppuccin/nix`（`home/theme.nix`）统一为 **Catppuccin Mocha Teal**，并同步了 Niri、Waybar、Rofi、SwayNC 与 Neovim 配色。首次引入或升级输入后，需先执行 `nix flake update` 更新 `flake.lock`。

系统模块已启用 PipeWire（ALSA / PulseAudio 兼容 / WirePlumber）、RTKit、`swaylock` PAM 认证与 UDisks2；LocalSend 由系统模块管理并开放 TCP/UDP 53317。主机配置已为 Btrfs 挂载叠加 `compress=zstd,noatime` 与按月 `autoScrub`，并启用按需 socket 激活的 Docker（`enableOnBoot = false`）。

QQ 和 Chrome 当前暂停安装：`home/apps.nix` 的两个安装项及 `modules/default.nix` 的源覆盖模块导入均已注释，构建不再包含这两个应用。

`modules/desktop-packages.nix` 保留了两个应用的固定版本、下载源及 SHA-256，但当前不启用。后续恢复时，需要同时取消安装项和模块导入的注释，并完成下载、哈希校验及打包验证。升级 nixpkgs 后，应核对并移除已不需要的覆盖。

## 日常检查与更新

在仓库目录执行。新增的 Nix 模块或脚本必须先纳入 Git 跟踪，本地 Git flake 才会包含它们。运行 `nix develop` 可进入包含 `just`、`nixfmt`、`nil`、`statix` 与 `deadnix` 的检查环境：

```bash
git add <新增文件路径>
just lint        # 运行 deadnix 与 statix 静态检查
just eval-all    # 分别求值 nixos 与 t480 主机配置
just test t480   # 临时激活验证（省略参数默认目标为 nixos）
just switch t480 # 持久切换系统与 Home Manager 配置
```

保留 DAE 时，锁定版本的上游模块会在求值中构建资源目录。首次检查允许构建这些依赖，不使用 `nix flake check --no-build`。

Home Manager 随 NixOS 一起部署，不单独执行 `home-manager switch`。Zsh 的 `update` 和 `hmupdate` 都在仓库根目录调用 `nixos-rebuild --flake .`，按本机主机名自动选择 `.#nixos` 或 `.#t480`；`nixconf` 编辑仓库根目录的 `flake.nix`，`zshrc` 编辑本机可写的 `~/.config/zsh/local.zsh`。

推送到 `master` 或提 PR 时，`.github/workflows/flake-check.yml` 会自动执行 `deadnix`、`statix` 与双主机求值检查；在无本地 Nix 的机器上，也可通过 GitHub Actions 手动运行 `Update Flake Lock` 工作流（`.github/workflows/update-flake-lock.yml`），在验证通过后自动更新并推送 `flake.lock`。

参考资料：

- [NixOS Manual](https://nixos.org/manual/nixos/stable/)
- [nixos-generate-config](https://wiki.nixos.org/wiki/Nixos-generate-config)
- [Flakes](https://wiki.nixos.org/wiki/Flakes)
