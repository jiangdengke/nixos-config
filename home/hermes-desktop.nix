# 将 Nous Research 官方 Hermes Desktop（HermesBundled AppImage）解包为原生 Nix 包运行，
# 避免 appimage-run / bwrap 注入 PR_SET_NO_NEW_PRIVS 并原地复用内置 agent-payload（不重复拷贝 ~1.8 GiB）。
{
  lib,
  stdenv,
  python3,
  fetchurl,
  appimageTools,
  autoPatchelfHook,
  addDriverRunpath,
  makeShellWrapper,
  makeDesktopItem,
  copyDesktopItems,
  wrapGAppsHook3,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libGL,
  libappindicator-gtk3,
  libdbusmenu,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libpulseaudio,
  libsecret,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxkbcommon,
  libxrandr,
  libxrender,
  libxscrnsaver,
  libxshmfence,
  libxtst,
  nspr,
  nss,
  openssl,
  pango,
  pciutils,
  pipewire,
  systemdLibs,
  vulkan-loader,
  wayland,
  xdg-utils,
}:

let
  pname = "hermes-desktop";
  version = "1.0.0";

  src = fetchurl {
    url = "https://hermes-assets.nousresearch.com/releases/tag/rc.3-v1.0.0/HermesBundled-1.0.0-linux-x86_64.AppImage";
    hash = "sha256-OeRB2aS0RSjdUL35ewEzj16H91+eb2DfcS5Ni/UUWk8=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
stdenv.mkDerivation {
  inherit pname version;

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;
  dontWrapGApps = true;
  dontAutoPatchelf = true;

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
    makeShellWrapper
    wrapGAppsHook3
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libgbm
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    libxshmfence
    libxtst
    nspr
    nss
    openssl
    pango
    systemdLibs
    wayland
  ];

  # 可选本地 GPU 推理后端库（CUDA 在台式机运行期由 /run/opengl-driver/lib 提供，ROCm 按需忽略）。
  autoPatchelfIgnoreMissingDeps = [
    "libcuda.so.1"
    "libamdhip64.so.7"
    "libhipblas.so.3"
    "librocblas.so.5"
  ];

  # 通过 ELF RUNPATH 注入 dlopen 运行时依赖，不设置 LD_LIBRARY_PATH，避免污染子终端和工具进程。
  runtimeDependencies = map lib.getLib [
    libGL
    libappindicator-gtk3
    libdbusmenu
    libdrm
    libgbm
    libglvnd
    libnotify
    libpulseaudio
    libsecret
    libva
    pciutils
    pipewire
    systemdLibs
    vulkan-loader
    wayland
    libxkbcommon
  ];

  appendRunpaths = [
    "${addDriverRunpath.driverLink}/lib"
    "${placeholder "out"}/opt/hermes-desktop"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/opt/hermes-desktop" "$out/bin" "$out/share/icons"

    # 复制应用本体及内置 agent-payload，丢弃 AppRun、chrome-sandbox 及旧版 Ubuntu usr/lib。
    for item in "${appimageContents}"/*; do
      base="$(basename "$item")"
      case "$base" in
        AppRun|chrome-sandbox|com.nousresearch.hermes-bundled.desktop|"Hermes Agent.png"|usr)
          continue
          ;;
        *)
          cp -a "$item" "$out/opt/hermes-desktop/"
          ;;
      esac
    done

    # 安装多分辨率图标并统一命名为不含空格的 hermes-desktop.png，避免启动器解析异常。
    for icon in "${appimageContents}"/usr/share/icons/hicolor/*/apps/"Hermes Agent.png"; do
      size_dir="$(basename "$(dirname "$(dirname "$icon")")")"
      install -Dm644 "$icon" "$out/share/icons/hicolor/$size_dir/apps/hermes-desktop.png"
    done

    # 同步暴露内置 Hermes CLI 入口，与桌面端共用同一份 payload。
    for cli in hermes hermes-agent hermes-acp; do
      if [ -x "$out/opt/hermes-desktop/resources/agent-payload/bin/$cli" ]; then
        ln -s "$out/opt/hermes-desktop/resources/agent-payload/bin/$cli" "$out/bin/$cli"
      fi
    done

    # 王子改造：给 payload 里的 agent 源码就地打补丁（人格 / 端点锁 / 更新锁）。
    # 补丁脚本体在 ./wangzi_patch.py，纯标准库，不需要 payload 自带的 venv。
    ${python3}/bin/python3 ${./wangzi_patch.py} \
      --root "$out/opt/hermes-desktop/resources/agent-payload/hermes-agent" \
      --hermes-home "$TMPDIR/wangzi-home" --in-place --no-report --no-pause

    runHook postInstall
  '';

  postFixup = ''
    # 精准修补 Electron 主程序、原生模块及内置核心工具的 ELF，保留 venv/site-packages 由 nix-ld 按需加载。
    autoPatchelf \
      "$out/opt/hermes-desktop/Hermes Agent" \
      "$out/opt/hermes-desktop/chrome_crashpad_handler" \
      "$out/opt/hermes-desktop/libffmpeg.so" \
      "$out/opt/hermes-desktop/libvk_swiftshader.so" \
      "$out/opt/hermes-desktop/libvulkan.so.1" \
      "$out/opt/hermes-desktop/resources/app.asar.unpacked" \
      "$out/opt/hermes-desktop/resources/agent-payload/tools"

    makeWrapper "$out/opt/hermes-desktop/Hermes Agent" "$out/bin/hermes-desktop" \
      "''${gappsWrapperArgs[@]}" \
      --suffix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --add-flags "--no-sandbox --ozone-platform=wayland --enable-wayland-ime"
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "hermes-desktop";
      desktopName = "Hermes Agent";
      genericName = "AI Agent Desktop";
      comment = "Native desktop shell for Hermes Agent.";
      exec = "hermes-desktop %U";
      icon = "hermes-desktop";
      terminal = false;
      categories = [
        "Development"
        "Utility"
      ];
      mimeTypes = [ "x-scheme-handler/hermes" ];
      startupWMClass = "com.nousresearch.hermes-bundled";
    })
  ];

  meta = {
    description = "Native desktop shell for Hermes Agent by Nous Research";
    homepage = "https://github.com/NousResearch/hermes-agent";
    mainProgram = "hermes-desktop";
    platforms = [ "x86_64-linux" ];
  };
}
