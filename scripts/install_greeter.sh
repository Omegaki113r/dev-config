#!/usr/bin/env bash
# Install the Quickshell login screen (greeter/) for greetd. Needs sudo.
#
#   scripts/install_greeter.sh              install or update, and turn greetd on
#                                           (it takes over at the next boot)
#   scripts/install_greeter.sh --uninstall  turn greetd off: back to the console login
#
# The login screen runs as the "greeter" user, which cannot read your home
# folder, so its files (with the theme, components, logo and wallpaper it
# shares with quickshell/) are copied to /etc/greetd/greeter.
# If it ever breaks: Ctrl+Alt+F2 gives the normal console login, and
# `scripts/install_greeter.sh --uninstall` undoes this.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DEST=/etc/greetd/greeter
CONFIG=/etc/greetd/config.toml

info() { printf '\033[1;33m::\033[0m %s\n' "$*"; }
die() { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

if [[ "${1:-}" == "--uninstall" ]]; then
    info "Turning greetd off (the console login comes back at the next boot)"
    sudo systemctl disable greetd.service
    if [[ -f "$CONFIG.orig" ]]; then
        info "Restoring the original $CONFIG"
        sudo mv -f "$CONFIG.orig" "$CONFIG"
    fi
    info "Removing $DEST"
    sudo rm -rf "$DEST"
    exit 0
fi
[[ $# -eq 0 ]] || die "unknown option: $1 (use --uninstall or nothing)"

for cmd in greetd quickshell start-hyprland; do
    command -v "$cmd" >/dev/null || die "$cmd is not installed"
done
id greeter >/dev/null 2>&1 || die "the 'greeter' user does not exist (it comes with the greetd package)"

info "Copying the login screen to $DEST"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp -rL "$REPO/greeter" "$tmp/greeter"       # -L: copy what the symlinks point to
rm -f "$tmp/greeter/config.toml"
sudo rm -rf "$DEST.new"
sudo cp -r "$tmp/greeter" "$DEST.new"
sudo chown -R root:root "$DEST.new"
sudo chmod -R u=rwX,go=rX "$DEST.new"
sudo rm -rf "$DEST"
sudo mv "$DEST.new" "$DEST"

if [[ -f "$CONFIG" && ! -f "$CONFIG.orig" ]] && ! grep -q '/etc/greetd/greeter/' "$CONFIG"; then
    info "Keeping the original greetd config as $CONFIG.orig"
    sudo cp -a "$CONFIG" "$CONFIG.orig"
fi
info "Installing $CONFIG"
sudo install -m 644 -o root -g root "$REPO/greeter/config.toml" "$CONFIG"

info "Turning greetd on"
sudo systemctl enable greetd.service

cat <<'EOF'

Done. The login screen appears at the next boot (on the first console).
  - Do not start greetd now: your current session runs on that console.
  - If something is wrong: Ctrl+Alt+F2, log in, and run
    scripts/install_greeter.sh --uninstall   (then reboot)
EOF
