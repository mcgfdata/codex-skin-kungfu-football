#!/bin/bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
PUBLIC_NAME='功夫女足'
EXTENSION_CSS="$PROJECT_ROOT/assets/kungfu-football-extension.css"
EXTENSION_ICON="$PROJECT_ROOT/assets/icon.jpg"
RUNTIME_CSS="$HOME/.codex/codex-dream-skin-studio/assets/dream-skin.css"
RUNTIME_ICON="$HOME/.codex/codex-dream-skin-studio/assets/kungfu-football-icon.jpg"
START_MARKER="/* CODEX_SKIN_KUNGFU_FOOTBALL_EXTENSION_START */"
END_MARKER="/* CODEX_SKIN_KUNGFU_FOOTBALL_EXTENSION_END */"

fail() {
  printf '%s样式扩展: %s\n' "$PUBLIC_NAME" "$*" >&2
  exit 1
}

assert_no_symlink_components() {
  local candidate="$1"
  while [ "$candidate" != "/" ]; do
    [ ! -L "$candidate" ] || fail "路径不能包含符号链接: $candidate"
    candidate="$(/usr/bin/dirname "$candidate")"
  done
}

[ -f "$EXTENSION_CSS" ] && [ ! -L "$EXTENSION_CSS" ] || fail "扩展样式文件缺失或不安全: $EXTENSION_CSS"
[ -f "$EXTENSION_ICON" ] && [ ! -L "$EXTENSION_ICON" ] || fail "输入框图标缺失或不安全: $EXTENSION_ICON"
[ -f "$RUNTIME_CSS" ] && [ ! -L "$RUNTIME_CSS" ] || fail "Dream Skin 运行时样式文件缺失: $RUNTIME_CSS"
assert_no_symlink_components "$RUNTIME_CSS"
assert_no_symlink_components "$RUNTIME_ICON"

icon_base64="$(/usr/bin/base64 < "$EXTENSION_ICON" | /usr/bin/tr -d '\n')" \
  || fail "无法编码输入框图标"
[ -n "$icon_base64" ] || fail "输入框图标编码为空"
icon_data_uri="data:image/jpeg;base64,$icon_base64"

temporary="$(/usr/bin/mktemp "${TMPDIR:-/tmp}/kungfufootball-css.XXXXXX")"
cleanup() {
  /bin/rm -f "$temporary"
}
trap cleanup EXIT

/usr/bin/awk -v start="$START_MARKER" -v end="$END_MARKER" '
  $0 == start { skipping = 1; next }
  $0 == end { skipping = 0; next }
  skipping == 1 { next }
  { lines[++count] = $0 }
  END {
    while (count > 0 && lines[count] == "") count -= 1
    for (i = 1; i <= count; i += 1) print lines[i]
  }
' "$RUNTIME_CSS" > "$temporary"

{
  /usr/bin/printf '%s\n' "$START_MARKER"
  /usr/bin/sed "s|__KUNGFU_FOOTBALL_ICON_DATA_URI__|$icon_data_uri|g" "$EXTENSION_CSS"
  /usr/bin/printf '%s\n' "$END_MARKER"
} >> "$temporary"

if /usr/bin/cmp -s "$temporary" "$RUNTIME_CSS"; then
  /bin/cp "$EXTENSION_ICON" "$RUNTIME_ICON"
  /bin/chmod 600 "$RUNTIME_ICON"
  printf '%s样式扩展已是最新。\n' "$PUBLIC_NAME"
  exit 0
fi

/bin/chmod 600 "$temporary"
/bin/mv "$temporary" "$RUNTIME_CSS"
temporary=""
/bin/cp "$EXTENSION_ICON" "$RUNTIME_ICON"
/bin/chmod 600 "$RUNTIME_ICON"
printf '%s样式扩展已应用到 Dream Skin 运行时。\n' "$PUBLIC_NAME"
