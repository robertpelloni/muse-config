#!/usr/bin/env bash
# sync.sh — reconcile this machine's standard files with the muse-config repo.
#
# Modes:
#   ./sync.sh              Dry-run (DEFAULT): print what would change, change nothing.
#   ./sync.sh --pull       Copy the machine's standard files INTO the repo layout
#                          (backup direction), then show git status.
#   ./sync.sh --push       Copy the repo's config/ files OUT to the machine
#                          (restore direction).
#   ./sync.sh --commit     With --pull: also git add + commit the result.
#                          (Pushing to GitHub stays a deliberate, separate step.)
#
# Safety:
#   - Refuses to copy anything matching the secret patterns in .gitignore
#     (*secret*, *credential*, *.pem, *.key, .env, token files...).
#   - Never touches ~/.ssh private keys. SSH configs reference key PATHS only.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SYSTEM_DIR="${MUSE_SYSTEM_DIR:-$HOME/workspace/system}"
MODE="dry-run"
DO_COMMIT=0
for arg in "$@"; do
  case "$arg" in
    --pull) MODE="pull" ;;
    --push) MODE="push" ;;
    --commit) DO_COMMIT=1 ;;
    --dry-run) MODE="dry-run" ;;
    *) echo "unknown arg: $arg" >&2; exit 2 ;;
  esac
done

# The standard file set (kept in step with MANIFEST.md).
FILES=(
  ssh_config_fleet
  ssh_config_viabox
  ssh-fleet-access.md
  language-policy-2026-12-16.md
  graduated-autonomy-policy-2026-12-12.md
  sidechat-memory-protocol.md
  bible2-api-push.py
  popup-census.py
  procexp-launch.ps1
  silence-pass.ps1
  cold-archive-silent.vbs
  soak-silent.vbs
)

is_secret_name() {
  case "$1" in
    *.env|.env|*secret*|*credential*|*.pem|*.key|*.token|token*.json|id_rsa*|id_ed25519|id_ecdsa*|id_dsa*) return 0 ;;
    *) return 1 ;;
  esac
}

copy_one() { # src dst
  local src="$1" dst="$2"
  if is_secret_name "$(basename "$src")"; then
    echo "SKIP (secret-pattern name): $src"
    return
  fi
  if [ "$MODE" = "dry-run" ]; then
    if [ -f "$dst" ] && cmp -s "$src" "$dst"; then
      echo "same:      $src"
    else
      echo "would copy: $src -> $dst"
    fi
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    echo "copied:    $src -> $dst"
  fi
}

echo "muse-config sync — mode: $MODE"
echo "repo:   $REPO_DIR"
echo "system: $SYSTEM_DIR"
echo

for f in "${FILES[@]}"; do
  case "$MODE" in
    pull|dry-run)
      # dry-run reports the pull direction (machine -> repo)
      [ -f "$SYSTEM_DIR/$f" ] && copy_one "$SYSTEM_DIR/$f" "$REPO_DIR/config/$f" \
        || echo "missing on machine: $SYSTEM_DIR/$f"
      ;;
    push)
      [ -f "$REPO_DIR/config/$f" ] && copy_one "$REPO_DIR/config/$f" "$SYSTEM_DIR/$f" \
        || echo "missing in repo: config/$f"
      ;;
  esac
done

if [ "$MODE" = "pull" ]; then
  echo
  (cd "$REPO_DIR" && git status --short)
  if [ "$DO_COMMIT" = "1" ]; then
    (cd "$REPO_DIR" && git add -A && git commit -m "sync: standard files from $(hostname) $(date +%F)" )
    echo "Committed locally. Push deliberately:  git -C \"$REPO_DIR\" push"
  fi
fi
