# dev-config

My Arch Linux + Hyprland setup: configs, wallpapers and setup notes.

## Table of Contents
- [Repository layout](#repository-layout)
- [Deploying the configs](#deploying-the-configs)
- [Desktop shortcuts](#desktop-shortcuts)
- [Lock screen and login screen](#lock-screen-and-login-screen)
- [Prerequisites](#prerequisites)
- [Setup](#setup)
- [Authenticate with GitHub](#authenticate-with-github)
- [Installing JetBrainsMono Nerd Font](#installing-jetbrainsmono-nerd-font)
- [Tmux](#tmux)
- [Configuring Shared Directory (VMware only)](#configuring-shared-directory-vmware-only)
- [Colors](#colors)
- [Audio](#audio)
- [Wi-Fi hotspot](#wi-fi-hotspot)
---
# Repository layout
| Path | Goes to | What |
| --- | --- | --- |
| `hypr/` | `~/.config/hypr` | Hyprland (`hyprland.lua`, Hyprland >= 0.57), hyprpaper and hypridle |
| `quickshell/` | `~/.config/quickshell` | Status bar and workspace bar (`Services/` = data, `Components/` = shared pieces, `Theme/` = colours, font, icons) |
| `nvim/` | `~/.config/nvim` | Neovim (lazy.nvim, Telescope, clangd) |
| `kitty/` | `~/.config/kitty` | Kitty terminal |
| `foot/` | `~/.config/foot` | Foot terminal (alternative to Kitty) |
| `tmux/` | `~/.config/tmux` | Tmux |
| `Wallpapers/` | `~/Pictures/Wallpapers` | Wallpapers used by hyprpaper |
| `greeter/` | `/etc/greetd/greeter` | Login screen for greetd (installed by `scripts/install_greeter.sh`, not by `sync_configs.sh`) |
| `scripts/` | | `sync_configs.sh`, `install_greeter.sh`, `create_hotspot.sh` |
| `notes/` | | Notes (Vim keys, local LLM in Neovim) |
| `TODO.md` | | Ideas and open items |

# Deploying the configs
`scripts/sync_configs.sh` copies every folder above between the repo and this machine:
```bash
scripts/sync_configs.sh status            # what differs between repo and machine
scripts/sync_configs.sh push              # repo -> machine (backs up what it replaces)
scripts/sync_configs.sh pull              # machine -> repo (then review with git diff)
scripts/sync_configs.sh push quickshell   # only some folders
```
- Both directions make the destination an exact copy, so files only in the destination are removed.
- `push` saves the replaced folders under `~/.local/state/dev-config/backups/<date>/`.
- `nvim/lazy-lock.json` is machine-specific and is never copied.
- Quickshell reloads by itself; for Hyprland run `hyprctl reload`.

# Desktop shortcuts
`ALT` is the main modifier.
| Keys / action | Does |
| --- | --- |
| `SUPER + L` | Lock the screen |
| `ALT + SHIFT + F` | Focus mode: hide both bars and turn on Do Not Disturb (press again to undo) |
| `ALT + T` / `ALT + E` / `ALT + SPACE` | Terminal (Kitty) / file manager (Dolphin) / app launcher (Rofi) |
| `ALT + 1..0`, `ALT + SHIFT + 1..0` | Go to workspace / move window to workspace |
| `ALT + RETURN` | Give the window its own workspace: it leaves home (workspace 1, the house, which tiles) for the first empty workspace from 2 up (11, 12, ... are added when 2-10 are taken) and fills the space between the bars; press again to bring it home. Workspaces 2+ never tile |
| Fullscreen in an app (F11, fullscreen video) | Same as `ALT + RETURN` on home, but the app stays in its own fullscreen mode; the bars stay visible |
| Click a workspace in the bottom bar | Go to that workspace |
| Click the audio icon | Volume popup: output device, volume, microphone, per-app volume (right click: mute, scroll: volume) |
| Click the RAM/CPU/GPU pill | System popup: uptime, CPU/GPU load and temperature, memory, network graph, disks |
| Click the bell | Notification panel (right click: Do Not Disturb) |
| Media controls (left of the bar) | Shown while something plays; click the title to open the player |
| Click the network icon | `nmtui` (network settings) |

# Lock screen and login screen
Both are written in Quickshell and share one look (`quickshell/Components/AuthScreen.qml`):
blurred wallpaper, clock, logo, password. Packages: `sudo pacman -S greetd hypridle`.

**Lock screen** (`quickshell/Lock/Lock.qml`, part of the normal quickshell config)
- Locks only when asked: `SUPER + L` (or `qs ipc call lock lock`). Automatic locking
  (idle, before sleep) is off; `hypr/hypridle.conf` says how to turn it on. The
  screen turns off after 15 minutes idle, without locking.
- The password is checked like a console login: 3 wrong passwords within
  15 minutes lock the account for 10 minutes (Arch's `pam_faillock` default).
- **If quickshell crashes while locked** you see a red "lock screen died" screen, and
  everything stays hidden. Press `Ctrl+Alt+F2`, log in, and run:
  ```
  hyprctl --instance 0 dispatch 'hl.dsp.exec_cmd("quickshell")'
  ```
  then go back with `Ctrl+Alt+F1`: the new quickshell locks again at once
  and your password unlocks.

**Login screen** (`greeter/`, run by [greetd](https://git.sr.ht/~kennylevinsen/greetd))
- Install or update it (needs sudo; takes effect at the next boot):
  ```
  scripts/install_greeter.sh
  ```
  It copies `greeter/` (with the theme, components, logo and wallpaper it shares
  with `quickshell/`) to `/etc/greetd/greeter`, because the login screen runs as
  the `greeter` user, which cannot read your home folder. Run it again after
  changing any of those files.
- After a correct password it starts `start-hyprland`, the same as typing it on a console.
- **If it breaks:** `Ctrl+Alt+F2` still gives the plain console login. From there,
  `scripts/install_greeter.sh --uninstall` turns greetd off again (then reboot).

# Prerequisites
- Minimal setup of Linux
# Setup
- Update/Upgrade OS
```bash
sudo pacman -Syu
```
- Install Hyprland
```bash
sudo pacman -S hyprland
```
- Install Terminal
    * Kitty
    ```bash
    sudo pacman -S kitty
    ```
- Wallpaper utility
```bash
sudo pacman -S hyprpaper
```
- Notification Daemon (started automatically over D-Bus when a notification arrives)
```bash
sudo pacman -S swaync
```
- Application Launcher
```bash
sudo pacman -S rofi
```
- File Manager
```bash
sudo pacman -S dolphin
```
- Terminal Multiplexer
```bash
sudo pacman -S tmux
```
- Text Editor
```bash
sudo pacman -S neovim
```
- C/C++ language server (used by Neovim)
```bash
sudo pacman -S clang
```
- Git
```bash
sudo pacman -S git
```
- AUR Helper
[Jguer/yay](https://github.com/Jguer/yay)
```bash
sudo pacman -S --needed git base-devel
git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si
```
- Web Browser
    * LibreWolf
    ```bash
    yay -S librewolf
    ```
- OpenSSH
```bash
sudo pacman -S openssh
```
- wget
```bash
sudo pacman -S wget
```
- Compression & Decompression
```bash
sudo pacman -S zip unzip
```
- CMake
```bash
sudo pacman -S cmake
```
- GIMP
```bash
sudo pacman -S gimp
```
- Quickshell
```bash
sudo pacman -S quickshell
```
- less
```bash
sudo pacman -S less
```
- pavucontrol
```bash
sudo pacman -S pavucontrol
```
- Primora <!-- TODO: add how to install -->
- Vulkan
```bash
sudo pacman -S vulkan-devel
```
> My GPU (as of 2026-03-31) is an AMD Radeon:
```bash
sudo pacman -S vulkan-radeon
```
- GDB
```bash
sudo pacman -S gdb
```
- valgrind
```bash
sudo pacman -S valgrind
```
# Authenticate with GitHub
- Generate SSH key
```bash
ssh-keygen -t ed25519 -C <EMAIL ADDRESS>
```
- Start SSH agent
```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```
- Copy generated SSH key to clipboard and add the key to GitHub
- Testing SSH connection
```bash
ssh -T git@github.com
```
- Setting git identity
```bash
git config --global user.name <GITHUB USERNAME>
git config --global user.email <GITHUB EMAIL>
```
- Changing https to ssh
    * Checking method
    ```bash
    git remote -v
    ```
    * Changing to ssh if https
    ```bash
    git remote set-url origin git@github.com:<USERNAME>/<REPOSITORY>.git
    ```
- If a passphrase was added during ssh-keygen and it should be submitted automatically
    * Create a config file
    ```bash
    touch ~/.ssh/config
    ```
    * Inside the config file
    ```bash
    Host github.com
        AddKeysToAgent yes
        IdentityFile ~/.ssh/id_ed25519
    ```
# Installing JetBrainsMono Nerd Font
Easiest: `sudo pacman -S ttf-jetbrains-mono-nerd`. Or by hand:
- Create a directory for the font and go into it
```bash
sudo mkdir -p /usr/share/fonts/JetBrainsMono
cd /usr/share/fonts/JetBrainsMono
```
- Download JetBrainsMono font
```bash
sudo wget https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
```
- Unzip & Remove
```bash
sudo unzip JetBrainsMono.zip
sudo rm JetBrainsMono.zip
```
- Rebuild the font cache
```bash
fc-cache -fv
```
- Verify
```bash
fc-list | grep -i JetBrainsMono
```
# Tmux
- The config is `tmux/tmux.conf`, deployed to `~/.config/tmux/tmux.conf`
- Install the plugin manager ([TPM](https://github.com/tmux-plugins/tpm)), then press `prefix + I` inside tmux to install the plugins
```bash
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```
# Configuring Shared Directory (VMware only)
Only needed when running as a VMware guest.
- Install Open VM Tools
```bash
sudo pacman -S open-vm-tools
```
- Enable and Start Open VM tools
```bash
sudo systemctl enable vmtoolsd.service
sudo systemctl start vmtoolsd.service
```
- Create mount point
```bash
sudo mkdir -p /mnt/hgfs
```
- Check shared directory
```bash
vmware-hgfsclient
```
- Mounting Shared directory
```bash
vmhgfs-fuse -o allow_other -o auto_unmount .host:/<Shared Directory Name> /mnt/hgfs
```
# Colors
[Gruvbox](https://github.com/morhetz/gruvbox) ([Figma](https://www.figma.com/community/file/840895380520234275/gruvbox-syntax-highlighting)).
The bars use these through `quickshell/Theme/Theme.qml`.

| Name | Dark | Light |
| --- | --- | --- |
| bg / bg0 | `#282828` | `#fbf1c7` |
| bg0_h | `#1d2021` | `#f9f5d7` |
| bg0_s | `#32302f` | `#f2e5bc` |
| bg1 | `#3c3836` | `#ebdbb2` |
| bg2 | `#504945` | `#d5c4a1` |
| bg3 | `#665c54` | `#bdae93` |
| bg4 | `#7c6f64` | `#a89984` |
| fg / fg1 | `#ebdbb2` | `#3c3836` |
| fg0 | `#fbf1c7` | `#282828` |
| fg2 | `#d5c4a1` | `#504945` |
| fg3 | `#bdae93` | `#665c54` |
| fg4 | `#a89984` | `#7c6f64` |
| gray | `#928374` | `#928374` |
| red | `#cc241d` / `#fb4934` | `#cc241d` / `#9d0006` |
| green | `#98971a` / `#b8bb26` | `#98971a` / `#79740e` |
| yellow | `#d79921` / `#fabd2f` | `#d79921` / `#b57614` |
| blue | `#458588` / `#83a598` | `#458588` / `#076678` |
| purple | `#b16286` / `#d3869b` | `#b16286` / `#8f3f71` |
| aqua | `#689d6a` / `#8ec07c` | `#689d6a` / `#427b58` |
| orange | `#d65d0e` / `#fe8019` | `#d65d0e` / `#af3a03` |

Where there are two values, the first is the normal color and the second the bright one.
# Audio
- Listing all available audio devices
```bash
pactl list short sinks
```
- Setting default output
```bash
pactl set-default-sink <OUTPUT DEVICE GOES HERE>
```
# Wi-Fi hotspot
Creates (first run only) and starts a hotspot with NetworkManager. It asks for the password, which NetworkManager stores; nothing secret is kept in this repo.
```bash
scripts/create_hotspot.sh [ssid] [wifi-interface]
```
