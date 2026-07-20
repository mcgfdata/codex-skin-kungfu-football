#!/bin/bash

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd -P)"
PUBLIC_NAME='功夫女足'
UPSTREAM_ARCHIVE_URL="https://github.com/Fei-Away/Codex-Dream-Skin/archive/refs/heads/main.zip"
DEFAULT_PRESET_ID="preset-kungfu-football-banner"
PRESET_IDS=(
  "preset-kungfu-football-banner"
  "preset-kungfu-football"
)
APPLY_NOW="true"
DRY_RUN="false"
TEMPORARY=""
THEME_PREPARED="false"

fail() {
  printf '%s完整设置器: %s\n' "$PUBLIC_NAME" "$*" >&2
  exit 1
}

assert_no_symlink_components() {
  local candidate="$1"
  while [ "$candidate" != "/" ]; do
    [ ! -L "$candidate" ] || fail "路径不能包含符号链接: $candidate"
    candidate="$(/usr/bin/dirname "$candidate")"
  done
}

cleanup() {
  [ -z "$TEMPORARY" ] || /bin/rm -rf "$TEMPORARY"
}
trap cleanup EXIT

while [ "$#" -gt 0 ]; do
  case "$1" in
    --no-apply) APPLY_NOW="false"; shift ;;
    --dry-run) DRY_RUN="true"; shift ;;
    *) fail "未知参数: $1" ;;
  esac
done

[ -n "${HOME:-}" ] || fail "HOME 环境变量为空"
HOME_ROOT="$(cd "$HOME" && pwd -P)" || fail "无法解析 HOME"
BASE_SWITCH="$HOME_ROOT/.codex/codex-dream-skin-studio/scripts/switch-theme-macos.sh"
BASE_COMPLETION_MARKER="$HOME_ROOT/Library/Application Support/CodexDreamSkinStudio/theme-backup.json"
BASE_COMMON="$HOME_ROOT/.codex/codex-dream-skin-studio/scripts/common-macos.sh"
BASE_START="$HOME_ROOT/.codex/codex-dream-skin-studio/scripts/start-dream-skin-macos.sh"

base_runtime_is_ready() {
  [ -x "$BASE_SWITCH" ] || return 1
  [ -f "$BASE_COMPLETION_MARKER" ] && [ ! -L "$BASE_COMPLETION_MARKER" ] || return 1
  [ "$(/usr/bin/plutil -extract schemaVersion raw -o - "$BASE_COMPLETION_MARKER" 2>/dev/null || true)" = "1" ] || return 1
  [ "$(/usr/bin/plutil -extract platform raw -o - "$BASE_COMPLETION_MARKER" 2>/dev/null || true)" = "darwin" ] || return 1
  [ "$(/usr/bin/plutil -extract configPath raw -o - "$BASE_COMPLETION_MARKER" 2>/dev/null || true)" = "$HOME_ROOT/.codex/config.toml" ]
}

base_runtime_scripts_available() {
  [ -x "$BASE_SWITCH" ] || return 1
  [ -f "$BASE_COMMON" ] && [ ! -L "$BASE_COMMON" ] || return 1
  [ -x "$BASE_START" ] || return 1
}

codex_is_running() {
  [ "$(/usr/bin/osascript -e 'application id "com.openai.codex" is running' 2>/dev/null || true)" = "true" ]
}

confirm_one_time_restart() {
  /usr/bin/osascript <<'APPLESCRIPT' >/dev/null
display dialog "功夫女足 已经准备好。Codex 接下来会自动退出并重新打开一次，无需使用终端或执行命令。" buttons {"稍后", "继续设置"} default button "继续设置" cancel button "稍后" with title "功夫女足 Codex 皮肤"
APPLESCRIPT
}

schedule_deferred_setup() {
  local upstream_archive="$1"
  local deferred_root="$HOME_ROOT/Library/Application Support/CodexSkinKungfuFootballSetup"
  local pending=""
  local project_copy=""
  local helper=""
  local log_path="$HOME_ROOT/Library/Logs/功夫女足 Setup.log"
  local label="com.mcgfdata.kungfu-football.setup.$$.${RANDOM:-0}"
  local preset_id=""

  assert_no_symlink_components "$deferred_root"
  /bin/mkdir -p "$deferred_root" "$HOME_ROOT/Library/Logs"
  /bin/chmod 700 "$deferred_root"
  pending="$(/usr/bin/mktemp -d "$deferred_root/pending.XXXXXX")"
  project_copy="$pending/project"
  /bin/mkdir -p "$project_copy/assets" "$project_copy/scripts"
  /bin/cp "$PROJECT_ROOT/assets/kungfu-football-extension.css" "$project_copy/assets/"
  /bin/cp "$PROJECT_ROOT/assets/icon.jpg" "$project_copy/assets/"
  /bin/cp "$PROJECT_ROOT/scripts/apply-runtime-extension-macos.sh" \
    "$PROJECT_ROOT/scripts/install-theme-macos.sh" "$project_copy/scripts/"
  for preset_id in "${PRESET_IDS[@]}"; do
    /bin/mkdir -p "$project_copy/presets/$preset_id"
    /bin/cp "$PROJECT_ROOT/presets/$preset_id/background.jpg" \
      "$PROJECT_ROOT/presets/$preset_id/theme.json" "$project_copy/presets/$preset_id/"
  done
  /bin/cp "$PROJECT_ROOT/scripts/finish-setup-macos.sh" "$pending/"
  /bin/cp "$upstream_archive" "$pending/Codex-Dream-Skin.zip"
  /bin/chmod 700 "$pending" "$project_copy" "$project_copy/assets" "$project_copy/scripts" \
    "$project_copy/scripts/apply-runtime-extension-macos.sh" \
    "$project_copy/scripts/install-theme-macos.sh" "$pending/finish-setup-macos.sh"
  /bin/chmod 600 "$project_copy/assets/kungfu-football-extension.css"
  /bin/chmod 600 "$project_copy/assets/icon.jpg"
  /bin/chmod 600 "$pending/Codex-Dream-Skin.zip"
  for preset_id in "${PRESET_IDS[@]}"; do
    /bin/chmod 700 "$project_copy/presets/$preset_id"
    /bin/chmod 600 "$project_copy/presets/$preset_id/background.jpg" \
      "$project_copy/presets/$preset_id/theme.json"
  done

  if ! confirm_one_time_restart; then
    /bin/rm -rf "$pending"
    printf '已保留%s主题文件，本次没有重启 Codex。\n' "$PUBLIC_NAME"
    return 1
  fi

  helper="$pending/finish-setup-macos.sh"
  /bin/launchctl submit -l "$label" -o "$log_path" -e "$log_path" -- \
    /usr/bin/env "HOME=$HOME_ROOT" /bin/bash "$helper" "$pending" "$label"
  printf '%s已准备完成；Codex 将自动重启一次并完成应用，无需执行任何命令。\n' "$PUBLIC_NAME"
}

schedule_deferred_existing_runtime_setup() {
  local deferred_root="$HOME_ROOT/Library/Application Support/CodexSkinKungfuFootballSetup"
  local pending=""
  local project_copy=""
  local helper=""
  local log_path="$HOME_ROOT/Library/Logs/功夫女足 Setup.log"
  local label="com.mcgfdata.kungfu-football.setup.$$.${RANDOM:-0}"
  local preset_id=""

  assert_no_symlink_components "$deferred_root"
  /bin/mkdir -p "$deferred_root" "$HOME_ROOT/Library/Logs"
  /bin/chmod 700 "$deferred_root"
  pending="$(/usr/bin/mktemp -d "$deferred_root/pending.XXXXXX")"
  project_copy="$pending/project"
  /bin/mkdir -p "$project_copy/assets" "$project_copy/scripts"
  /bin/cp "$PROJECT_ROOT/assets/kungfu-football-extension.css" "$project_copy/assets/"
  /bin/cp "$PROJECT_ROOT/assets/icon.jpg" "$project_copy/assets/"
  /bin/cp "$PROJECT_ROOT/scripts/apply-runtime-extension-macos.sh" \
    "$PROJECT_ROOT/scripts/install-theme-macos.sh" "$project_copy/scripts/"
  for preset_id in "${PRESET_IDS[@]}"; do
    /bin/mkdir -p "$project_copy/presets/$preset_id"
    /bin/cp "$PROJECT_ROOT/presets/$preset_id/background.jpg" \
      "$PROJECT_ROOT/presets/$preset_id/theme.json" "$project_copy/presets/$preset_id/"
  done
  /bin/cp "$PROJECT_ROOT/scripts/finish-setup-macos.sh" "$pending/"
  /bin/chmod 700 "$pending" "$project_copy" "$project_copy/assets" "$project_copy/scripts" \
    "$project_copy/scripts/apply-runtime-extension-macos.sh" \
    "$project_copy/scripts/install-theme-macos.sh" "$pending/finish-setup-macos.sh"
  /bin/chmod 600 "$project_copy/assets/kungfu-football-extension.css"
  /bin/chmod 600 "$project_copy/assets/icon.jpg"
  for preset_id in "${PRESET_IDS[@]}"; do
    /bin/chmod 700 "$project_copy/presets/$preset_id"
    /bin/chmod 600 "$project_copy/presets/$preset_id/background.jpg" \
      "$project_copy/presets/$preset_id/theme.json"
  done

  if ! confirm_one_time_restart; then
    /bin/rm -rf "$pending"
    printf '已保留%s主题文件，本次没有重启 Codex。\n' "$PUBLIC_NAME"
    return 1
  fi

  helper="$pending/finish-setup-macos.sh"
  /bin/launchctl submit -l "$label" -o "$log_path" -e "$log_path" -- \
    /usr/bin/env "HOME=$HOME_ROOT" /bin/bash "$helper" --existing-runtime "$pending" "$label"
  printf '%s已准备完成；Codex 将自动重启一次并完成应用，无需执行任何命令。\n' "$PUBLIC_NAME"
}

if [ "$DRY_RUN" = "true" ]; then
  printf '会检测基础运行时：%s\n' "$BASE_SWITCH"
  printf '会检测设置完成标记：%s\n' "$BASE_COMPLETION_MARKER"
  printf '已有运行时脚本时会直接复用，不重新下载官方仓库。\n'
  printf '缺失时会从官方仓库下载：%s\n' "$UPSTREAM_ARCHIVE_URL"
  printf '设置不需要 Git、Python 或额外 Node.js。\n'
  printf '首次设置会在确认后自动重启 Codex 一次，无需退出后执行命令。\n'
  printf '会准备两套样式：%s、%s\n' "${PRESET_IDS[0]}" "${PRESET_IDS[1]}"
  "$PROJECT_ROOT/scripts/finish-setup-macos.sh" --dry-run
  exit 0
fi

if ! base_runtime_is_ready && base_runtime_scripts_available; then
  "$PROJECT_ROOT/scripts/install-theme-macos.sh" --no-apply
  if [ "$APPLY_NOW" = "true" ]; then
    if codex_is_running; then
      schedule_deferred_existing_runtime_setup
      exit 0
    fi
    "$BASE_SWITCH" --id "$DEFAULT_PRESET_ID"
    exit 0
  fi
  "$BASE_SWITCH" --id "$DEFAULT_PRESET_ID" --no-apply
  printf '两套%s样式已保存，默认样式“功夫女足 · 今日开踢”已设为活动主题；下次从 Codex Dream Skin 启动时生效。\n' "$PUBLIC_NAME"
  exit 0
fi

if ! base_runtime_is_ready; then
  "$PROJECT_ROOT/scripts/install-theme-macos.sh" --no-apply
  THEME_PREPARED="true"
  TEMPORARY="$(/usr/bin/mktemp -d "${TMPDIR:-/tmp}/kungfufootball-runtime.XXXXXX")"
  /usr/bin/curl --fail --location --silent --show-error --retry 3 \
    --proto '=https' --tlsv1.2 \
    --output "$TEMPORARY/Codex-Dream-Skin.zip" "$UPSTREAM_ARCHIVE_URL"
  /usr/bin/ditto -x -k "$TEMPORARY/Codex-Dream-Skin.zip" "$TEMPORARY"
  RUNTIME_INSTALLER="$TEMPORARY/Codex-Dream-Skin-main/macos/scripts/install-dream-skin-macos.sh"
  [ -f "$RUNTIME_INSTALLER" ] || fail "官方基础运行时设置器缺失"

  if codex_is_running; then
    if [ "$APPLY_NOW" = "true" ]; then
      if schedule_deferred_setup "$TEMPORARY/Codex-Dream-Skin.zip"; then
        exit 0
      fi
      exit 0
    fi
    printf '%s主题已准备好；本次按要求不重启 Codex。\n' "$PUBLIC_NAME"
    exit 0
  fi

  if ! /bin/bash "$RUNTIME_INSTALLER" --no-launch; then
    fail "官方基础运行时设置未完成"
  fi
fi

base_runtime_is_ready || fail "基础运行时设置后仍缺少脚本或完成标记"

if [ "$APPLY_NOW" = "true" ]; then
  "$PROJECT_ROOT/scripts/install-theme-macos.sh"
  exit 0
fi

[ "$THEME_PREPARED" = "true" ] || "$PROJECT_ROOT/scripts/install-theme-macos.sh" --no-apply
"$BASE_SWITCH" --id "$DEFAULT_PRESET_ID" --no-apply
printf '两套%s样式已保存，默认样式“功夫女足 · 今日开踢”已设为活动主题；下次从 Codex Dream Skin 启动时生效。\n' "$PUBLIC_NAME"
