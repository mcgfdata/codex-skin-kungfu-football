#!/bin/bash

set -euo pipefail

ARCHIVE_URL="https://github.com/mcgfdata/codex-skin-kungfu-football/archive/refs/heads/main.zip"
PUBLIC_NAME='功夫女足'
TEMPORARY=""

cleanup() {
  [ -z "$TEMPORARY" ] || /bin/rm -rf "$TEMPORARY"
}
trap cleanup EXIT

if [ "${1:-}" = "--dry-run" ]; then
  printf '会从 GitHub 下载%s设置仓库：%s\n' "$PUBLIC_NAME" "$ARCHIVE_URL"
  printf '下载后会运行 scripts/setup-skin-macos.sh。\n'
  exit 0
fi

TEMPORARY="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/kungfufootball-skill.XXXXXX")"
/usr/bin/curl --fail --location --silent --show-error --retry 3 \
  --proto '=https' --tlsv1.2 \
  --output "$TEMPORARY/skin.zip" "$ARCHIVE_URL"
/usr/bin/ditto -x -k "$TEMPORARY/skin.zip" "$TEMPORARY"
SETUP="$TEMPORARY/codex-skin-kungfu-football-main/scripts/setup-skin-macos.sh"
[ -f "$SETUP" ] || { printf '%s完整设置器缺失。\n' "$PUBLIC_NAME" >&2; exit 1; }
/bin/bash "$SETUP" "$@"
