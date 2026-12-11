# TODO

## Top bar ideas (not built yet)
- [ ] **Calendar**: click the clock for a month calendar, in the same style as the volume popup.
- [ ] **Keyboard battery**: the Logitech wireless keyboard reports a battery *level*
      (`/sys/class/power_supply/hidpp_battery_0/capacity_level`: Normal / Low / Critical),
      not a percentage. Show an icon only when it is low.
- [ ] **Hyprland state hints**: small icons when the "magic" scratchpad workspace is open,
      when a window is fullscreen, and that focus mode is on.
- [ ] **Power menu**: click the logo for lock / logout / suspend / reboot / shut down.
      Lock is `qs ipc call lock lock`; the same buttons could go on the login screen.
- [ ] **Pending updates count**: needs `pacman-contrib` (`checkupdates`); click runs
      the system update in a terminal.
- [ ] **Screenshot button** (needs `grim` + `slurp`), **colour picker** (`hyprpicker`),
      **clipboard history** (`wl-clipboard` + `cliphist`).
- [ ] **Weather**: needs internet access, e.g. wttr.in (the service sees a location query).

## Probably not worth it on this machine
- Bluetooth: no Bluetooth adapter.
- Brightness: external monitor, so laptop brightness controls do not apply
  (`ddcutil` could control the XG2405 over DDC/CI if ever wanted).
- Keyboard layout: only English (US) is used.
- System tray: no tray apps running yet; useful once apps like Discord or Steam are used.

## Other open items
- [ ] Quickshell warns it was built against Qt 6.12.0 while the system has 6.12.1
      ("likely to cause crashes"). Fix: a rebuilt package, `sudo pacman -Syu`.
- [ ] README: the "Primora" setup entry has no install instructions yet.
- [ ] The old hotspot password is still in git history (it was hardcoded in
      `initialize_access_point.sh`); change it if it was a real one.
- [ ] `notes/neovim-local-llm.txt` assumes an RX 6800 XT GPU; this machine has an
      integrated Radeon Vega (Raven 2). Check before following it here.
