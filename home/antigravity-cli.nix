# 直接拉取 Google 官方发布的 Antigravity CLI（agy）预编译二进制包，
# 以便紧跟上游最新版本而不必等待 nixpkgs 同步更新。
{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  versionCheckHook,
}:

stdenvNoCC.mkDerivation {
  pname = "antigravity-cli";
  version = "1.5.30";

  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.30-6546581994995712/linux-x64/cli_linux_x64.tar.gz";
    hash = "sha512-3lKllDd3gQBc+W4oc24V+eGYq+xsRzo2ato8lgcnmNN6YyfIr05il+m62l86FBnGhliNhdCaxZo4M1Ul2Z3IaA==";
  };

  sourceRoot = ".";

  nativeBuildInputs = lib.optionals stdenvNoCC.hostPlatform.isElf [ autoPatchelfHook ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 antigravity $out/bin/agy

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Google's Go-based terminal user interface (TUI) agent client";
    homepage = "https://antigravity.google";
    changelog = "https://antigravity.google/changelog";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "agy";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
}
