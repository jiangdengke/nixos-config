"""Fetch, filter, validate, and apply local DAE subscription nodes."""

from __future__ import annotations

import base64
import json
import os
import re
import subprocess
import sys
import urllib.parse
from pathlib import Path

SUB_URL_PATH = Path("/etc/dae/sub-url")
CONFIG_PATH = Path("/etc/dae/config.dae")
BEGIN_MARKER = "# BEGIN AUTO-NODES"
END_MARKER = "# END AUTO-NODES"


def decode_subscription(raw: bytes) -> list[str]:
    text = raw.decode("utf-8", errors="ignore").strip()
    if "://" in text:
        return text.splitlines()
    padded = text + "=" * (-len(text) % 4)
    return base64.b64decode(padded).decode("utf-8", errors="ignore").splitlines()


def is_valid_vmess(uri: str) -> bool:
    payload = uri[len("vmess://") :].strip()
    if not payload:
        return False
    try:
        padded = payload + "=" * (-len(payload) % 4)
        data = json.loads(base64.b64decode(padded).decode("utf-8"))
        return isinstance(data, dict) and bool(data.get("add")) and bool(data.get("port"))
    except Exception:
        return False


def filter_nodes(lines: list[str]) -> tuple[list[str], dict[str, int]]:
    kept: list[str] = []
    dropped: dict[str, int] = {}

    for raw_line in lines:
        line = raw_line.strip()
        if not line or "://" not in line:
            continue
        if "'" in line or any(ord(ch) < 32 for ch in line):
            dropped["unsafe-chars"] = dropped.get("unsafe-chars", 0) + 1
            continue

        parsed = urllib.parse.urlparse(line)
        scheme = parsed.scheme.lower()
        qs = urllib.parse.parse_qs(parsed.query)
        sec = qs.get("security", [""])[0].lower()
        typ = qs.get("type", [""])[0].lower()
        flow = qs.get("flow", [""])[0].lower()

        reason: str | None = None
        if scheme in ("socks", "socks5", "socks4", "http"):
            reason = "plaintext-socks-or-http"
        elif scheme == "vless":
            if typ == "xhttp":
                reason = "unsupported-xhttp"
            elif flow == "xtls-rprx-vision":
                # Work around dae 2.1.3 upstream issue #1183 (inner TLS 1.3 stall).
                reason = "dae-vision-bug"
            elif sec not in ("tls", "reality"):
                reason = "plaintext-vless"
        elif scheme == "vmess" and not is_valid_vmess(line):
            reason = "invalid-vmess"

        if reason is not None:
            dropped[reason] = dropped.get(reason, 0) + 1
        else:
            kept.append(line)

    return kept, dropped


def dae_asset_dir() -> str | None:
    out = subprocess.check_output(
        ["systemctl", "show", "-p", "Environment", "--value", "dae.service"],
        text=True,
    )
    match = re.search(r"DAE_LOCATION_ASSET=(\S+)", out)
    return match.group(1) if match else None


def main() -> int:
    if not SUB_URL_PATH.is_file() or not CONFIG_PATH.is_file():
        return 0

    sub_url = SUB_URL_PATH.read_text(encoding="utf-8").strip()
    if not sub_url:
        return 0

    old_config = CONFIG_PATH.read_text(encoding="utf-8")
    pattern = re.compile(
        rf"([ \t]*{re.escape(BEGIN_MARKER)}\n)([\s\S]*?)([ \t]*{re.escape(END_MARKER)})"
    )
    if not pattern.search(old_config):
        print("AUTO-NODES markers not found in /etc/dae/config.dae; skipping.", file=sys.stderr)
        return 0

    raw = subprocess.check_output(
        ["curl", "-fsSL", "--retry", "3", "--retry-delay", "2", "--max-time", "20", sub_url]
    )
    kept, dropped = filter_nodes(decode_subscription(raw))
    print(f"dae-sub-sync: kept={len(kept)} dropped={dropped}")
    if not kept:
        print("dae-sub-sync: no compatible nodes found; keeping existing config.", file=sys.stderr)
        return 1

    rendered_nodes = "\n".join(f"  '{uri}'" for uri in kept) + "\n"
    new_config = pattern.sub(
        lambda m: f"{m.group(1)}{rendered_nodes}{m.group(3)}",
        old_config,
        count=1,
    )
    if new_config == old_config:
        print("dae-sub-sync: node list unchanged.")
        return 0

    # dae validate strictly requires a .dae filename suffix.
    tmp_path = CONFIG_PATH.with_name("config.tmp.dae")
    fd = os.open(tmp_path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as fh:
        fh.write(new_config)
    os.chmod(tmp_path, 0o600)

    env = os.environ.copy()
    asset_dir = dae_asset_dir()
    if asset_dir:
        env["DAE_LOCATION_ASSET"] = asset_dir

    try:
        subprocess.run(["dae", "validate", "-c", str(tmp_path)], check=True, env=env)
    except Exception:
        tmp_path.unlink(missing_ok=True)
        raise

    os.replace(tmp_path, CONFIG_PATH)
    subprocess.run(["systemctl", "try-restart", "dae.service"], check=True)
    print("dae-sub-sync: updated /etc/dae/config.dae and restarted dae.service.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
