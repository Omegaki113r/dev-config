#!/usr/bin/env bash
# Keep the configs in this repo and on this machine in sync.
#
#   scripts/sync_configs.sh status   show what differs (default)
#   scripts/sync_configs.sh pull     machine -> repo    (review with `git diff` after)
#   scripts/sync_configs.sh push     repo -> machine    (backs up everything it replaces)
#
# Optionally name entries to limit it, e.g. `scripts/sync_configs.sh push quickshell hypr`.
# Both directions make the destination match the source exactly, so files that
# exist only in the destination are removed (push keeps a backup first; for pull,
# git has the history).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_ROOT="${XDG_STATE_HOME:-$HOME/.local/state}/dev-config/backups"

# <path in repo>:<path on this machine>. One list drives every command.
ENTRIES=(
    "hypr:$CONFIG/hypr"
    "kitty:$CONFIG/kitty"
    "nvim:$CONFIG/nvim"
    "quickshell:$CONFIG/quickshell"
    "foot:$CONFIG/foot"
    "tmux:$CONFIG/tmux"
    "Wallpapers:$HOME/Pictures/Wallpapers"
)

# Top-level names never copied in either direction (machine-specific state)
EXCLUDES=(lazy-lock.json)

usage() { sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

is_excluded() {
    local name
    for name in "${EXCLUDES[@]}"; do [[ $1 == "$name" ]] && return 0; done
    return 1
}

# Make $2 an exact copy of $1, keeping excluded names that already exist in $2.
# Copies over the existing files first and only then deletes what the source
# no longer has, so the destination is never half-empty (Quickshell reloads on
# every change and fails if it catches files missing).
mirror() {
    local src=$1 dst=$2 entry rel
    mkdir -p "$dst"
    for entry in "$src"/* "$src"/.[!.]*; do
        [[ -e $entry || -L $entry ]] || continue
        is_excluded "$(basename "$entry")" && continue
        cp -a -- "$entry" "$dst/"
    done
    (cd "$dst" && find . -mindepth 1 -depth -print0) | while IFS= read -r -d '' rel; do
        rel=${rel#./}
        is_excluded "${rel%%/*}" && continue
        [[ -e $src/$rel || -L $src/$rel ]] || rm -rf -- "${dst:?}/$rel"
    done
}

status_entry() {
    local repo_path=$1 live=$2 diff_excludes=() name
    for name in "${EXCLUDES[@]}"; do diff_excludes+=(-x "$name"); done
    if [[ ! -e $live ]]; then
        echo "$repo_path: not on this machine ($live)"
    elif diff -rq "${diff_excludes[@]}" "$REPO/$repo_path" "$live" >/dev/null 2>&1; then
        echo "$repo_path: in sync"
    else
        echo "$repo_path: differs"
        diff -rq "${diff_excludes[@]}" "$REPO/$repo_path" "$live" 2>&1 \
            | sed -e "s#$REPO/##g" -e "s#$HOME#~#g" -e 's/^/    /' || true
    fi
}

command=${1:-status}
shift || true
[[ $command == -h || $command == --help ]] && usage

selected=()
for entry in "${ENTRIES[@]}"; do
    if [[ $# -eq 0 ]]; then selected+=("$entry"); continue; fi
    for want in "$@"; do [[ ${entry%%:*} == "${want%/}" ]] && selected+=("$entry"); done
done
[[ ${#selected[@]} -gt 0 ]] || { echo "No matching entries: $*" >&2; exit 1; }

case $command in
    status)
        for entry in "${selected[@]}"; do status_entry "${entry%%:*}" "${entry#*:}"; done
        ;;
    pull)
        for entry in "${selected[@]}"; do
            repo_path=${entry%%:*} live=${entry#*:}
            if [[ ! -e $live ]]; then echo "skip $repo_path: $live does not exist"; continue; fi
            mirror "$live" "$REPO/$repo_path"
            echo "pulled $repo_path"
        done
        echo "Review with: git -C '$REPO' status && git -C '$REPO' diff"
        ;;
    push)
        backup="$BACKUP_ROOT/$(date +%Y-%m-%d_%H-%M-%S)"
        for entry in "${selected[@]}"; do
            repo_path=${entry%%:*} live=${entry#*:}
            if [[ -e $live ]]; then
                mkdir -p "$backup"
                cp -a -- "$live" "$backup/$repo_path"
            fi
            mirror "$REPO/$repo_path" "$live"
            echo "pushed $repo_path -> $live"
        done
        [[ -d ${backup} ]] && echo "Backup of what was replaced: $backup"
        echo "Hyprland: run 'hyprctl reload' if it did not pick up the change."
        ;;
    *)
        usage 1
        ;;
esac
