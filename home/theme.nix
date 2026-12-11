# 全桌面 Catppuccin Mocha Teal 统一配色入口（基于 catppuccin/nix）。
{ lib, pkgs, ... }:

let
  # 锁定 nixpkgs（pnpm 11.27.0）下 catppuccin/nix 从源码构建 vscode 扩展会在 fetchPnpmDeps 阶段触发
  # prebuild-install@7.1.3 的 ENOENT 故障且拉取 580 个 npm 包极慢；此处复用同版本 nixpkgs 预编译扩展
  # 并离线调用其内置 compileTheme 预编译主题与 .flag，完全保留 catppuccin.vscode 的声明式 accent 能力。
  catppuccinVscodePrebuilt = lib.makeOverridable (
    {
      catppuccinOptions ? { },
    }:
    let
      baseExt = pkgs.vscode-extensions.catppuccin.catppuccin-vsc;
      extSubdir = "share/vscode/extensions/${baseExt.vscodeExtUniqueId}";
    in
    pkgs.runCommand "vscode-extension-catppuccin-vsc-${baseExt.version}"
      {
        nativeBuildInputs = [ pkgs.nodejs ];
        CATPPUCCIN_OPTIONS = builtins.toJSON catppuccinOptions;
        inherit (baseExt)
          version
          vscodeExtPublisher
          vscodeExtName
          vscodeExtUniqueId
          ;
      }
      ''
        mkdir -p "$out/${extSubdir}"
        cp -rL "${baseExt}/${extSubdir}/." "$out/${extSubdir}/"
        chmod -R u+w "$out/${extSubdir}"
        node - "$out/${extSubdir}" <<'EOF'
        const fs = require("node:fs/promises");
        const path = require("node:path");
        const Module = require("node:module");

        const extDir = process.argv[2];
        const opts = JSON.parse(process.env.CATPPUCCIN_OPTIONS || "{}");
        const vscodeOpts = { ...opts };
        if ("accent" in vscodeOpts && !("accentColor" in vscodeOpts)) {
          vscodeOpts.accentColor = vscodeOpts.accent;
        }

        const pending = [];
        const mockVscode = {
          ColorThemeKind: { Light: 1, Dark: 2, HighContrast: 3, HighContrastLight: 4 },
          ConfigurationTarget: { Global: 1 },
          FilePermission: { Readonly: 1 },
          Uri: {
            file: (p) => ({ fsPath: p }),
            joinPath: (base, ...segs) => ({ fsPath: path.join(base.fsPath, ...segs) }),
          },
          window: {
            createOutputChannel: () => ({ info: () => {}, warn: () => {}, error: () => {} }),
            showInformationMessage: async () => {},
            showErrorMessage: (m) => { throw new Error("catppuccin-vsc: " + m); },
            onDidChangeActiveColorTheme: () => ({ dispose: () => {} }),
          },
          workspace: {
            getConfiguration: (section) => ({
              get: (k) => (section === "catppuccin" ? vscodeOpts[k] : undefined),
            }),
            onDidChangeConfiguration: () => ({ dispose: () => {} }),
            fs: {
              stat: async () => { throw new Error("ENOENT"); },
              writeFile: (uri, buf) => {
                const p = fs.writeFile(uri.fsPath, buf);
                pending.push(p);
                return p;
              },
            },
          },
          extensions: { getExtension: () => undefined },
          commands: { executeCommand: () => {} },
        };

        const origLoad = Module._load;
        Module._load = function (req, parent, isMain) {
          if (req === "vscode") return mockVscode;
          return origLoad.apply(this, arguments);
        };

        (async () => {
          const ext = require(path.join(extDir, "dist/main.cjs"));
          await ext.activate({
            extensionUri: { fsPath: extDir },
            asAbsolutePath: (p) => path.join(extDir, p),
            subscriptions: [],
          });
          await Promise.all(pending);
        })().catch((err) => {
          console.error(err);
          process.exit(1);
        });
        EOF
        test -f "$out/${extSubdir}/themes/.flag"
      ''
  ) { };
in
{
  catppuccin = {
    enable = true;
    # 显式按需启用各模块，消除 autoEnable 过渡警告，并避免接管手写布局配置。
    autoEnable = false;
    flavor = "mocha";
    accent = "teal";
    sources.vscode = catppuccinVscodePrebuilt;

    bat.enable = true;
    btop.enable = true;
    delta.enable = true;
    eza.enable = true;
    fcitx5 = {
      enable = true;
      # 由 home/fcitx5/classicui.conf 维护完整字号与外观选项，此处仅安装圆角主题包。
      apply = false;
      enableRounded = true;
    };
    fzf.enable = true;
    gtk.icon.enable = true;
    kitty.enable = true;
    kvantum.enable = true;
    mpv.enable = true;
    nvim.enable = true;
    skim.enable = true;
    starship.enable = true;
    swaylock.enable = true;
    tmux = {
      enable = true;
      # Catppuccin Tmux v2.x 圆角药丸样式（在插件加载前设置，status-right 放在 home/programs/common.nix 插件之后）
      extraConfig = ''
        set -g @catppuccin_window_status_style "rounded"
        set -g @catppuccin_status_background "none"
        set -g @catppuccin_window_text " #W"
        set -g @catppuccin_window_current_text " #W"
        set -g @catppuccin_window_current_number_color "#{@thm_teal}"
        set -g @catppuccin_status_left_separator " "
        set -g @catppuccin_status_right_separator ""
        set -g @catppuccin_status_connect_separator "no"
        set -g @catppuccin_date_time_text " %H:%M"
      '';
    };
    vscode.profiles.default = {
      enable = true;
      accent = "teal";
    };
    wlogout.enable = true;
    yazi.enable = true;
    zsh-syntax-highlighting.enable = true;

    # 生成 ~/.config/waybar/catppuccin.css，由自定义 colors-waybar.css 导入。
    waybar = {
      enable = true;
      mode = "createLink";
    };
  };
}
