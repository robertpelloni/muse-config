#!/usr/bin/env bash
# bw-env.sh — Bitwarden env injector (bash / Linux & macOS).
#
# Pulls credential values from Bitwarden AT RUNTIME and prints
# `export NAME=value` lines to STDOUT for the caller to eval — the
# standard bw-run pattern:
#
#   eval "$(./bw-env.sh)"                 # all names in names.map
#   eval "$(./bw-env.sh HUGGINGFACE_TOKEN)"
#   ./bw-env.sh --check                   # names + FOUND/MISSING only
#   ./bw-env.sh --sync                    # bw sync first
#
# Values go ONLY to stdout, ONLY in eval mode, ONLY as export lines for
# the caller's own shell. They are never written to a file, never sent
# to stderr, never logged. All status chatter goes to stderr so eval
# never swallows it. --check prints no values anywhere.
#
# The master password is typed by Robert into Bitwarden's OWN unlock
# prompt (`bw unlock --raw`). This script never sees, stores, or logs
# it; the session key lives only in this process's environment.
#
# Exit codes: 0 = every requested name resolved, 1 = bw CLI missing,
# 2 = not logged in (run `bw login` yourself first), 3 = some missing.
set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAP_FILE="$SCRIPT_DIR/names.map"
CHECK=0
SYNC=0
NAMES=()
for arg in "$@"; do
  case "$arg" in
    --check) CHECK=1 ;;
    --sync) SYNC=1 ;;
    -*) echo "bw-env: unknown flag: $arg" >&2; exit 2 ;;
    *) NAMES+=("$arg") ;;
  esac
done

note() { echo "bw-env: $*" >&2; }

# --- bw CLI present? -------------------------------------------------------
if ! command -v bw >/dev/null 2>&1; then
  note "Bitwarden CLI (bw) not found on PATH."
  note "Install it (see env-helper/README.md), then run: bw login"
  exit 1
fi

# --- vault state -----------------------------------------------------------
bw_status() {
  bw status 2>/dev/null | sed -n 's/.*"status"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1
}
STATUS="$(bw_status)"
case "$STATUS" in
  unauthenticated|unknown|"")
    note "Bitwarden is not logged in on this machine."
    note "Run this yourself (your credentials, your step):  bw login"
    exit 2
    ;;
  locked)
    note "vault is locked - Bitwarden will now ask for your master password itself."
    # bw reads the password from the terminal via its own prompt and
    # prints ONLY the session key. The password never passes through
    # this script's variables in readable form beyond the key itself.
    BW_SESSION="$(bw unlock --raw)" || { note "unlock did not complete. Nothing was set."; exit 2; }
    export BW_SESSION
    ;;
esac
[ "$SYNC" = "1" ] && bw sync --quiet >/dev/null 2>&1

# --- read the name map (NAMES ONLY) ---------------------------------------
declare -A MAP=()
while IFS='=' read -r k v; do
  k="$(echo "$k" | tr -d '[:space:]')"
  v="$(echo "$v" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [ -z "$k" ] && continue
  case "$k" in \#*) continue ;; esac
  MAP["$k"]="$v"
done < "$MAP_FILE"

if [ "${#NAMES[@]}" -eq 0 ]; then
  NAMES=("${!MAP[@]}")
fi

# --- resolve ---------------------------------------------------------------
OK=0
MISSING=0
for name in "${NAMES[@]}"; do
  item="${MAP[$name]:-}"
  if [ -z "$item" ]; then
    if [ "$CHECK" = "1" ]; then echo "MISSING  $name  (not in names.map)"; else note "MISSING  $name  (not in names.map)"; fi
    MISSING=$((MISSING+1))
    continue
  fi
  value="$(bw get password "$item" 2>/dev/null)"
  if [ $? -ne 0 ] || [ -z "$value" ]; then
    if [ "$CHECK" = "1" ]; then echo "MISSING  $name  (no Bitwarden item named '$item')"; else note "MISSING  $name  (no Bitwarden item named '$item')"; fi
    MISSING=$((MISSING+1))
    continue
  fi
  if [ "$CHECK" = "1" ]; then
    echo "FOUND    $name"
  else
    printf 'export %s=%q\n' "$name" "$value"
    note "OK       $name"
  fi
  value=""
  OK=$((OK+1))
done

note "$OK resolved, $MISSING missing."
[ "$MISSING" -gt 0 ] && exit 3
exit 0
