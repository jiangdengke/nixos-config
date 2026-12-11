# 将 Kettu 官方 AppImage 解包并用 autoPatchelfHook 链接为原生 Nix 包运行，
# 避免 appimage-run / bwrap 注入 PR_SET_NO_NEW_PRIVS 导致内置终端无法 sudo 或 SSH 权限异常。
{
  lib,
  stdenv,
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
  pango,
  pciutils,
  pipewire,
  systemdLibs,
  vulkan-loader,
  wayland,
  xdg-utils,
}:

let
  pname = "kettu";
  version = "0.1.63";

  src = fetchurl {
    url = "https://github.com/KettuAI/Kettu/releases/download/v${version}/Kettu-x86_64.AppImage";
    hash = "sha256-4K7f77uGMg773r7xSCI5hkI5hAKkyK7ENAtO1BS1fgw=";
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
  dontWrapGApps = true;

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
    pango
    systemdLibs
    wayland
  ];

  # 通过 ELF RUNPATH 注入 dlopen 运行时依赖，不设置 LD_LIBRARY_PATH，避免污染 Kettu 启动的子终端与 Agent。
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
    "${placeholder "out"}/opt/kettu"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/opt/kettu" "$out/bin" "$out/share/icons"

    # 仅复制应用本体，丢弃 AppRun、chrome-sandbox 及老旧 Ubuntu 捆绑的 usr/lib。
    for item in "${appimageContents}"/*; do
      base="$(basename "$item")"
      case "$base" in
        AppRun|chrome-sandbox|kettu.desktop|kettu.png|usr)
          continue
          ;;
        *)
          cp -a "$item" "$out/opt/kettu/"
          ;;
      esac
    done

    cp -a "${appimageContents}/usr/share/icons/hicolor" "$out/share/icons/"

    runHook postInstall
  '';

  postFixup = ''
    makeWrapper "$out/opt/kettu/kettu" "$out/bin/kettu" \
      "''${gappsWrapperArgs[@]}" \
      --suffix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --add-flags "--no-sandbox --ozone-platform=wayland --enable-wayland-ime"
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "kettu";
      desktopName = "Kettu";
      genericName = "AI Agent Workspace";
      comment = "A beautifully crafted desktop workbench for terminal coding agents.";
      exec = "kettu %U";
      icon = "kettu";
      terminal = false;
      categories = [
        "Development"
        "Utility"
      ];
      startupWMClass = "kettu";
    })
  ];

  meta = {
    description = "A beautifully crafted desktop workbench for terminal coding agents";
    homepage = "https://github.com/KettuAI/Kettu";
    mainProgram = "kettu";
    platforms = [ "x86_64-linux" ];
  };
}
