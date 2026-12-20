#!/usr/bin/env bash
# Downloads the latest ZMK firmware artifact from GitHub Actions and flashes
# the left and/or right Sofle Choc Pro halves onto the NICENANO bootloader drive.
# Works on Linux (Arch/Omarchy with or without automount) and macOS.
set -euo pipefail
cd "$(dirname "$0")"

VOLUME_LABEL="NICENANO"
WORKFLOW_FILE="build.yml"
ARTIFACT_NAME="firmware"

FLASH_LEFT=false
FLASH_RIGHT=false
FLASH_RESET=false
RUN_ID=""
LOCAL_PATH=""

usage() {
  cat << 'EOF'
Usage: ./flash.sh [options]

Without --left or --right, flashes the left half first and then the right half.

Options:
  -l, --left          Flash only the left (central) half
  -r, --right         Flash only the right (peripheral) half
      --reset         Flash settings_reset firmware instead of the regular firmware
      --run <id>      Download firmware from a specific GitHub Actions run ID
      --from <path>   Use a local firmware directory or .zip instead of GitHub Actions
  -h, --help          Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    -l|--left)  FLASH_LEFT=true; shift ;;
    -r|--right) FLASH_RIGHT=true; shift ;;
    --reset)    FLASH_RESET=true; shift ;;
    --run)      RUN_ID="${2:?Missing run ID}"; shift 2 ;;
    --from)     LOCAL_PATH="${2:?Missing path}"; shift 2 ;;
    -h|--help)  usage; exit 0 ;;
    *)          echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

if ! $FLASH_LEFT && ! $FLASH_RIGHT; then
  FLASH_LEFT=true
  FLASH_RIGHT=true
fi

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m  ✓\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31mError:\033[0m %s\n' "$*" >&2; exit 1; }

prepare_firmware() {
  if [[ -n "$LOCAL_PATH" ]]; then
    if [[ -d "$LOCAL_PATH" ]]; then
      FW_DIR="$LOCAL_PATH"
    elif [[ -f "$LOCAL_PATH" && "$LOCAL_PATH" == *.zip ]]; then
      info "Extracting $LOCAL_PATH..."
      unzip -q "$LOCAL_PATH" -d "$TMP_DIR/fw"
      FW_DIR="$TMP_DIR/fw"
    else
      err "Invalid --from path: $LOCAL_PATH (expected directory or .zip)"
    fi
    return
  fi

  command -v gh >/dev/null 2>&1 || err "GitHub CLI (gh) is required (or pass --from <dir|zip>)."

  if [[ -z "$RUN_ID" ]]; then
    info "Finding latest successful $WORKFLOW_FILE run on GitHub..."
    RUN_ID=$(gh run list --workflow "$WORKFLOW_FILE" --status success --limit 1 --json databaseId -q '.[0].databaseId')
    [[ -n "$RUN_ID" ]] || err "No successful workflow run found for $WORKFLOW_FILE."
  fi

  info "Downloading artifact '$ARTIFACT_NAME' from run #$RUN_ID..."
  mkdir -p "$TMP_DIR/fw"
  gh run download "$RUN_ID" --name "$ARTIFACT_NAME" --dir "$TMP_DIR/fw"
  FW_DIR="$TMP_DIR/fw"
  ok "Firmware downloaded."
}

find_uf2() {
  local side=$1
  local pattern
  if $FLASH_RESET; then
    pattern="sofle_choc_pro_${side}-settings_reset-zmk.uf2"
  else
    pattern="sofle_choc_pro_${side}-zmk.uf2"
  fi
  local found
  found=$(find "$FW_DIR" -maxdepth 2 -type f -name "$pattern" | head -n 1)
  [[ -n "$found" ]] || err "Could not find $pattern in $FW_DIR"
  printf '%s' "$found"
}

detect_mount() {
  if [[ "$(uname -s)" == "Darwin" ]]; then
    [[ -d "/Volumes/$VOLUME_LABEL" ]] && { printf '/Volumes/%s' "$VOLUME_LABEL"; return 0; }
    return 1
  fi

  # Linux: check if already mounted
  local target=""
  if command -v findmnt >/dev/null 2>&1; then
    target=$(findmnt -rn -S "LABEL=$VOLUME_LABEL" -o TARGET 2>/dev/null | head -n 1 || true)
  fi
  if [[ -n "$target" && -d "$target" ]]; then
    printf '%s' "$target"
    return 0
  fi

  # Linux: if the bootloader block device is attached but not auto-mounted, mount via udisksctl
  local dev="/dev/disk/by-label/$VOLUME_LABEL"
  if [[ -b "$dev" ]] && command -v udisksctl >/dev/null 2>&1; then
    udisksctl mount -b "$dev" --no-user-interaction >/dev/null 2>&1 || true
    target=$(findmnt -rn -S "LABEL=$VOLUME_LABEL" -o TARGET 2>/dev/null | head -n 1 || true)
    if [[ -n "$target" && -d "$target" ]]; then
      printf '%s' "$target"
      return 0
    fi
  fi

  return 1
}

wait_for_bootloader() {
  local side_label=$1
  info "Connect the $side_label half via USB and enter bootloader mode (double-tap Reset or press ADJUST + BOOT)."
  printf '    Waiting for %s volume' "$VOLUME_LABEL" >&2
  local mount_point=""
  while ! mount_point=$(detect_mount); do
    printf '.' >&2
    sleep 1
  done
  printf '\n' >&2
  ok "Detected $VOLUME_LABEL at $mount_point" >&2
  printf '%s' "$mount_point"
}

wait_for_disconnect() {
  local timeout=20
  local elapsed=0
  while detect_mount >/dev/null 2>&1; do
    sleep 0.5
    elapsed=$((elapsed + 1))
    if (( elapsed >= timeout * 2 )); then
      break
    fi
  done
}

flash_half() {
  local side=$1
  local side_label=$2
  local uf2
  uf2=$(find_uf2 "$side")

  local mount_point
  mount_point=$(wait_for_bootloader "$side_label")

  info "Copying $(basename "$uf2") -> $mount_point ..."
  # On macOS/Linux FAT bootloaders, cp may report EIO at the very end because
  # the controller reboots immediately after receiving the final UF2 block.
  cp "$uf2" "$mount_point/" 2>/dev/null || true
  sync || true
  wait_for_disconnect
  ok "$side_label half flashed!"
}

prepare_firmware

if $FLASH_LEFT; then
  flash_half "left" "LEFT"
fi

if $FLASH_RIGHT; then
  flash_half "right" "RIGHT"
fi

info "All done!"
