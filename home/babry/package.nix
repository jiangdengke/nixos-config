# 将 Babry v0.5.0 官方完整版（原生截图/标注/贴图/后台托盘 + GPUI 图形工作台）打包为原生 Nix 包，
# 通过 ELF RUNPATH 注入 dlopen 依赖，并用 wrapper 补充运行期外部命令与禁止写入用户本地 .desktop。
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeShellWrapper,
  fontconfig,
  libnotify,
  libxcb,
  libxkbcommon,
  systemdLibs,
  wayland,
  wl-clipboard,
}:

let
  pname = "babry";
  version = "0.5.0";
in
stdenv.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = "https://github.com/kregonia/babry/releases/download/v${version}/babry-amd64-linux-v${version}.tar.gz";
    hash = "sha256-LFPK+G1H0KYmLvvJbuD5XMxlB+LV6SERd0OAHXmLioA=";
  };

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeShellWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    libxkbcommon
    libxcb
    wayland
    systemdLibs
    fontconfig.lib
  ];

  # 通过 ELF RUNPATH 注入 dlopen 运行时依赖，确保 babry-gui 在无 LD_LIBRARY_PATH 污染下加载 Wayland/systemd/fontconfig。
  runtimeDependencies = map lib.getLib [
    wayland
    systemdLibs
    fontconfig.lib
    libxkbcommon
    libxcb
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/babry "$out/bin/babry"
    install -Dm755 bin/babry-gui "$out/bin/babry-gui"

    install -Dm644 io.github.kregonia.Babry.desktop \
      "$out/share/applications/io.github.kregonia.Babry.desktop"
    install -Dm644 babry-mark.svg \
      "$out/share/icons/hicolor/scalable/apps/io.github.kregonia.Babry.svg"

    install -Dm644 LICENSE "$out/share/licenses/babry/LICENSE"
    install -Dm644 licenses/gpui/LICENSE-APACHE \
      "$out/share/licenses/babry/gpui/LICENSE-APACHE"

    runHook postInstall
  '';

  # 两者均使用 wrapProgram，保持 $out/bin/.babry-wrapped 通过 current_exe().parent() 能定位同级 $out/bin/babry-gui；
  # 设置 BABRY_NO_DESKTOP_INSTALL=1 避免 daemon 向 ~/.local/share/applications 写入易失效的 store 路径 .desktop。
  postFixup = ''
    for prog in "$out/bin/babry" "$out/bin/babry-gui"; do
      wrapProgram "$prog" \
        --prefix PATH : "${
          lib.makeBinPath [
            fontconfig
            wl-clipboard
            libnotify
          ]
        }" \
        --set-default BABRY_NO_DESKTOP_INSTALL 1
    done
  '';

  meta = {
    description = "Wayland screenshot, annotation, pin, and GPUI workbench tool";
    homepage = "https://github.com/kregonia/babry";
    license = lib.licenses.asl20;
    mainProgram = "babry";
    platforms = [ "x86_64-linux" ];
  };
}
