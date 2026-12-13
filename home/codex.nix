# 直接使用 OpenAI GitHub Release 官方静态 musl 二进制打包 Codex CLI，
# 免去本地 Rust 源码编译，同时补齐 daemon 校验所需的包内布局与工具软链。
{
  lib,
  stdenvNoCC,
  fetchurl,
  zstd,
  installShellFiles,
  writeText,
  ripgrep,
  bubblewrap,
  versionCheckHook,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "codex";
  version = "0.177.4";

  strictDeps = true;

  src = fetchurl {
    url = "https://github.com/openai/codex/releases/download/rust-v${finalAttrs.version}/codex-x86_64-unknown-linux-musl.zst";
    hash = "sha256-H3DpYg8xH5xA/yRjrj9bRCJ0WUZBBK9a8EftG8aK8SE=";
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  nativeBuildInputs = [
    zstd
    installShellFiles
  ];

  # 保持 $out/bin/codex 为原始 ELF（不套 shell wrapper），避免触发 daemon 可执行文件内容校验失败。
  installPhase = ''
    runHook preInstall

    install -d "$out/bin"
    zstd -d "$src" -o "$out/bin/codex"
    chmod 0755 "$out/bin/codex"

    install -Dm444 \
      ${
        writeText "codex-package.json" (
          builtins.toJSON {
            layoutVersion = 1;
            inherit (finalAttrs) version;
            target = "x86_64-unknown-linux-musl";
            variant = "codex";
            entrypoint = "bin/codex";
            resourcesDir = "codex-resources";
          }
        )
      } \
      "$out/codex-package.json"

    install -d "$out/codex-path" "$out/codex-resources"
    ln -s ${lib.getExe ripgrep} "$out/codex-path/rg"
    ln -s ${lib.getExe bubblewrap} "$out/codex-resources/bwrap"

    installShellCompletion --cmd codex \
      --bash <("$out/bin/codex" completion bash) \
      --fish <("$out/bin/codex" completion fish) \
      --zsh <("$out/bin/codex" completion zsh)

    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  meta = {
    description = "Lightweight coding agent that runs in your terminal";
    homepage = "https://github.com/openai/codex";
    changelog = "https://raw.githubusercontent.com/openai/codex/refs/tags/rust-v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "codex";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
  };
})
