#!/usr/bin/env bash
# Antigravity Khmer Wallpapers — Angkor Edition by Heang (v1.3.1)
# Copyright (c) 2026 Heang (@biggdoqq6) — MIT License
set -euo pipefail

REPO_OWNER="biggdoqq6"
REPO_NAME="antigravity-khmer-wallpapers"
REF="${ANGKOR_REF:-main}"
BASE_URL="https://raw.githubusercontent.com/${REPO_OWNER}/${REPO_NAME}/${REF}"

BUNDLE=(
  "angkor-cli.cjs"
  "angkor-main.js"
  "angkor-cute-pack.js"
  "angkor-engine.js"
  "angkor-ui.js"
  "version.json"
)

ACTION="${1:-install}"
CUSTOM_PATH="${2:-}"

if [ "$ACTION" = "-h" ] || [ "$ACTION" = "--help" ]; then
  cat <<EOF
Antigravity Khmer Wallpapers — Angkor Edition by Heang (v1.3.1)

Usage:
  curl -fsSL ${BASE_URL}/install.sh | bash
  curl -fsSL ${BASE_URL}/install.sh | bash -s -- [install|uninstall|restore|status|verify] [app-or-asar-path]
EOF
  exit 0
fi

OS="$(uname -s)"
if [ "$OS" != "Darwin" ] && [ "$OS" != "Linux" ]; then
  echo "Error: Unsupported OS ($OS). On Windows, run install.ps1 in PowerShell." >&2
  exit 1
fi

if ! command -v node >/dev/null 2>&1; then
  echo "Error: Node.js 18+ is required (https://nodejs.org)." >&2
  exit 1
fi

NODE_MAJOR="$(node -p "process.versions.node.split('.')[0]" 2>/dev/null || echo 0)"
if [ "$NODE_MAJOR" -lt 18 ]; then
  echo "Error: Node.js 18+ is required (found $(node -v))." >&2
  exit 1
fi

TMP_DIR=""
cleanup() {
  if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then rm -rf "$TMP_DIR"; fi
}
trap cleanup EXIT

SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [ -n "$SCRIPT_DIR" ] && [ -f "${SCRIPT_DIR}/angkor-cli.cjs" ] && [ -f "${SCRIPT_DIR}/angkor-engine.js" ]; then
  WORK_DIR="$SCRIPT_DIR"
else
  TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/angkor-wallpapers.XXXXXX")"
  WORK_DIR="$TMP_DIR"
  echo "==> Downloading Angkor Edition (${REF}) from github.com/${REPO_OWNER}/${REPO_NAME} ..."
  for file in "${BUNDLE[@]}"; do
    if command -v curl >/dev/null 2>&1; then
      curl -fsSL "${BASE_URL}/${file}" -o "${WORK_DIR}/${file}"
    elif command -v wget >/dev/null 2>&1; then
      wget -qO "${WORK_DIR}/${file}" "${BASE_URL}/${file}"
    else
      echo "Error: curl or wget is required." >&2
      exit 1
    fi
  done
fi

echo ""
echo "Antigravity Khmer Wallpapers — Angkor Edition by Heang (v1.3.1)"
echo ""

CLI_ARGS=("${WORK_DIR}/angkor-cli.cjs" "$ACTION")
if [ -n "$CUSTOM_PATH" ]; then CLI_ARGS+=("$CUSTOM_PATH"); fi

node "${CLI_ARGS[@]}"

if [ "$ACTION" = "install" ]; then
  echo ""
  echo "Done! Reopen Antigravity and click Themes (or press Option+Cmd+W / Ctrl+Alt+W) — Angkor Edition by Heang."
elif [ "$ACTION" = "uninstall" ] || [ "$ACTION" = "restore" ]; then
  echo ""
  echo "Done! Original Antigravity restored."
fi
