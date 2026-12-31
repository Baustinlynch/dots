# Dotfiles

Personal dotfiles for a modern Wayland desktop setup.

## Overview

This repository contains configuration files for:

### Core Desktop
- **Mango** — Lightweight tag-based Wayland compositor (replaced Niri on 2026-11-12)
- **Noctalia** — Desktop shell: bar, launcher, notifications, wallpaper, lock screen, control center
- **kbdlight** — MacBook keyboard-backlight animations (own repo: [Baustinlynch/kbdlight](https://github.com/Baustinlynch/kbdlight)): GTK app, systemd service, Noctalia widget/panel. Laptop/MacBook profile only; this repo tracks only its settings (`dotfiles/kbdlight/`)
- **Zed** — Code editor settings
- **Obsidian** — Notes application settings
- **btop** — Process monitor
- **Alacritty** — Terminal emulator configuration
- **Fish** — Shell config (`config.fish`, `conf.d/`, completions; `fish_variables` is gitignored state)

### Applications
- **Steam**, **Spotify**, **Tor Browser**, and many other applications

> [!NOTE]
> Noctalia replaced the old **Waybar / Fuzzel / Mako / Waypaper** stack on
> [2026-11-08](https://docs.noctalia.dev/noctalia/). The legacy configs under
> `dotfiles/waybar`, `dotfiles/fuzzel`, `dotfiles/mako`, and `dotfiles/waypaper`
> are kept only for reference.

A package-by-package install checklist for a fresh machine lives in
**[APPS.md](APPS.md)** (Fedora, COPR, Flatpak and manual installs).

## Installation

### Fedora (recommended)

The easiest way to recreate this setup on Fedora is to follow the **[Fedora Setup Guide](FEDORA_SETUP.md)**.

Or run the bundled installer, which enables the repos, installs the packages
and links the configs below in one pass:

```bash
git clone https://github.com/Baustinlynch/dots ~/dots
~/dots/install-mango-noctalia.sh
```

It accepts `--no-apps`, `--with-dev`, `--skip-packages`, `--dry-run`,
`--profile desktop` and other flags; see `--help`.

To do it manually, install the desktop packages (see the [Fedora Setup Guide](FEDORA_SETUP.md)),
then symlink the configs (live configs link into the repo — edits apply instantly):

```bash
git clone https://github.com/Baustinlynch/dots ~/dots
cd ~/dots

# Symlink app config dirs
ln -s ~/dots/dotfiles/alacritty ~/.config/alacritty
ln -s ~/dots/dotfiles/btop      ~/.config/btop
ln -s ~/dots/dotfiles/zed       ~/.config/zed
ln -s ~/dots/dotfiles/obsidian  ~/.config/obsidian
ln -s ~/dots/dotfiles/mango     ~/.config/mango
ln -s ~/dots/dotfiles/fish      ~/.config/fish
ln -s ~/dots/dotfiles/gtk-3.0   ~/.config/gtk-3.0
ln -s ~/dots/dotfiles/systemd   ~/.config/systemd
ln -s ~/dots/dotfiles/nwg-displays ~/.config/nwg-displays
# kbdlight settings (MacBook/laptop profile only; the app itself is cloned
# separately — see below)
ln -s ~/dots/dotfiles/kbdlight  ~/.config/kbdlight

# Symlink single files
ln -s ~/dots/dotfiles/hyfetch.json  ~/.config/hyfetch.json
ln -s ~/dots/dotfiles/mimeapps.list ~/.config/mimeapps.list

# Portals config (plain copy, not linked)
mkdir -p ~/.config/xdg-desktop-portal
cp dotfiles/mango/mango-portals.conf ~/.config/xdg-desktop-portal/

# Machine overlay: pick this machine's profile
ln -s machines/laptop.conf  ~/dots/dotfiles/mango/machine.conf
ln -s machines/laptop.toml  ~/dots/dotfiles/alacritty/machine.toml

# Noctalia machine profile
mkdir -p ~/.config/noctalia
ln -s ~/dots/dotfiles/noctalia/machines/laptop.toml ~/.config/noctalia/config.toml

# kbdlight app (MacBook/laptop profile only — needs smc::kbd_backlight).
# Installs the app, user service, Noctalia plugin and udev rules; settings
# come from the dotfiles/kbdlight symlink above.
git clone https://github.com/Baustinlynch/kbdlight.git ~/kbdlight
~/kbdlight/install.sh

# Archived niri config (deprecated, kept for reference)
ln -s ~/dots/dotfiles/niri ~/.config/niri

# Desktop entry is installed system-wide by the Slick package
# (dotfiles/applications/ is reference only)
```

Noctalia's GUI writes its overrides to `~/.local/state/noctalia/settings.toml`
(symlinked into the repo as `dotfiles/noctalia/settings.toml`; those win over
the files above). On a new machine, link it after Noctalia has created the
state dir:

```bash
mkdir -p ~/.local/state/noctalia
ln -s ~/dots/dotfiles/noctalia/settings.toml ~/.local/state/noctalia/settings.toml
```

If the link disappears (Noctalia rewrote it atomically), restore it with
`ln -sf`. Runtime data in `~/.local/state/noctalia/` (clipboard, screen-time,
caches) stays machine-local.

## Machine variants

Per-machine settings live in `machines/` overlays selected by a symlink:

| App | Shared | Machine overlays | Selector (gitignored) |
|-----|--------|------------------|-----------------------|
| Mango | `dotfiles/mango/config.conf`, `keybind.conf` | `machines/laptop.conf`, `machines/desktop.conf` | `~/.config/mango/machine.conf` symlink (also lives at `dotfiles/mango/machine.conf`) |
| Noctalia | `dotfiles/noctalia/shared.toml` | `machines/laptop.toml`, `machines/desktop.toml` | `~/.config/noctalia/config.toml` symlink |
| Alacritty | `dotfiles/alacritty/alacritty.toml` | `machines/laptop.toml`, `machines/desktop.toml` | `dotfiles/alacritty/machine.toml` symlink |

Laptop = single display, scroller everywhere, trackpad,
brightness keys, font 10.5
Desktop = 1440p + 1080p displays: tiling on both monitors, no trackpad
(DDC/CI brightness keys), font 13. To switch a machine's
profile, point its `machine.*` symlink at the other overlay.
```

Noctalia keeps its own settings in `~/.config/noctalia/` (created on first run).

### Catppuccin Theme

To apply the Catppuccin theme:

```bash
cp dotfiles/alacritty/alacritty.toml ~/.config/alacritty/
cp -r dotfiles/btop/themes/catppuccin_frappe.theme ~/.config/btop/themes/
```

(Noctalia provides its own theming — palette and wallpaper theming are handled
in `noctalia` Settings; see https://docs.noctalia.dev/noctalia/theming/.)

## Customization

### Keybindings (Mango)

Keybinds mirror the old Niri setup; tags replace workspaces and the scroller
layout replaces scrollable columns:

| Key | Action |
|-----|--------|
| `Super + Return` | Open terminal (Alacritty) |
| `Super + Space` | Open Noctalia launcher |
| `Super + S` | Open Noctalia control center |
| `Super + Shift + ,` | Open Noctalia settings |
| `Alt + Tab` | Noctalia window switcher |
| `Super + Shift + S` | Screenshot with annotate editor |
| `Super + Alt + L` | Lock screen |
| `Super + Q` | Close window |
| `Super + Shift + E` | Quit Mango |
| `Super + 1..9` | View tag 1..9 |
| `Super + Ctrl + 1..9` | Move window to tag 1..9 |
| `Super + W` | Cycle layout (tile/scroller/monocle/deck) |

### Noctalia

Noctalia's settings GUI (`Super + Shift + ,`) manages the bar widgets, wallpaper,
notifications, and theming without editing config files. GUI-managed TOML lives
at `~/.local/state/noctalia/settings.toml`, symlinked into this repo as
`dotfiles/noctalia/settings.toml`; it wins over the compositor/overlay config at
`~/.config/noctalia/config.toml` (a symlink to `dotfiles/noctalia/machines/<machine>.toml`).
A full annotated example is available in the
[documentation](https://docs.noctalia.dev/noctalia/configuration/).

## Reference

- [Mango Documentation](https://mangowm.github.io/docs/)
- [Noctalia Mango Setup](https://docs.noctalia.dev/noctalia/compositor-settings/mango/)
- [Zed Website](https://zed.dev)
- [Obsidian Website](https://obsidian.md)
- [btop GitHub](https://github.com/Grtanner/btop)
- [Alacritty Website](https://alacritty.org)

## License

This repository contains configuration files for personal use.
