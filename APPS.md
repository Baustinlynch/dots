# Applications

Everything the configs in this repo expect, split into **day-to-day apps** and
**development tooling**. Use this as the "what do I need installed" checklist
when setting up a new machine; see [FEDORA_SETUP.md](FEDORA_SETUP.md) for the
full rebuild walkthrough.

> Derived from the files in `dotfiles/` and verified against the Fedora 45
> machine on 2026-12-14. Package names are Fedora/Terra/COPR/Flathub names.

## Install at a glance

### Day-to-day

```bash
# Terra repo (mangowm, Steam, some proprietary apps)
sudo dnf install --nogpgcheck \
  --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release

# Fedora repos
sudo dnf install mangowm noctalia alacritty fish btop hyfetch macchina \
                 qalculate-gtk mate-polkit orca rpi-imager ddcutil \
                 nautilus pavucontrol qdirstat \
                 wl-clipboard xdg-utils \
                 steam discord slack tor-browser libreoffice gimp \
                 jetbrains-mono-fonts google-noto-sans-fonts \
                 google-noto-color-emoji-fonts

# COPRs
sudo dnf copr enable sneexy/zen-browser && sudo dnf install zen-browser
sudo dnf copr enable echolive/slick      && sudo dnf install slick

# Flathub
flatpak remote-add --if-not-exists flathub \
  https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install flathub md.obsidian.Obsidian com.orcaslicer.OrcaSlicer \
                       com.github.IsmaelMartinez.teams_for_linux \
                       com.spotify.Client org.signal.Signal cc.spek.Spek \
                       it.mijorus.gearlever org.vinegarhq.Sober
```

### Development

```bash
# Fedora repos
sudo dnf install git curl wget htop ripgrep fd-find jq \
                 vim neovim gcc gcc-c++ make cmake \
                 python3 nodejs golang rustup java-25-openjdk-headless

# OpenCode
sudo dnf copr enable sureclaw/opencode && sudo dnf install opencode

# Zed (also listed under day-to-day, used as the code editor)
flatpak install flathub dev.zed.Zed
```

---

## Day-to-day apps

### Desktop / window manager

| App | Package | Referenced by |
|-----|---------|---------------|
| Mango | `mangowm` (Terra) | `dotfiles/mango/*` |
| Noctalia | `noctalia` (+ `noctalia-greeter` optional) | `dotfiles/noctalia/*`, `exec_once=noctalia`, every IPC bind |
| kbdlight | `git clone Baustinlynch/kbdlight` → `~/kbdlight`, then `./install.sh` | `dotfiles/kbdlight/config.json`, Noctalia `[widget.kbdlight]` — MacBook/laptop profile only (`smc::kbd_backlight`) |
| Alacritty | `alacritty` | `dotfiles/alacritty/*`, `Super+Return` |
| Fish | `fish` | `dotfiles/fish/*`, Alacritty's shell |
| btop | `btop` | `dotfiles/btop/*` |
| polkit MATE agent | `mate-polkit` | `exec_once=/usr/libexec/polkit-mate-authentication-agent-1` |
| Gear Lever | `it.mijorus.gearlever` (Flatpak) | manages the AppImage installs below |

### Everyday tools

| App | Package | Referenced by |
|-----|---------|---------------|
| Zen Browser | `zen-browser` (COPR) / `org.mozilla.zen-browser` (Flatpak) | `Super+B`, `dotfiles/mimeapps.list` |
| Obsidian | `md.obsidian.Obsidian` (Flatpak) | `dotfiles/obsidian/*`, `Super+O` |
| hyfetch | `hyfetch` + `macchina` (backend set in `hyfetch.json`) | `config.fish` greeting |
| qalculate | `qalculate-gtk` | `XF86Calculator` bind runs `qalculate-gtk` |
| Orca screen reader | `orca` | `Super+Alt+S` |
| Raspberry Pi Imager | `rpi-imager` | `dotfiles/fish/functions/rpi-imager.fish` |
| ddcutil | `ddcutil` | optional DDC/CI brightness binds in `machines/desktop.conf` |
| wtype | not packaged — build to `~/.local/bin/wtype` | `Ctrl+Alt+Minus` em-dash bind |
| wl-clipboard, xdg-utils | `wl-clipboard`, `xdg-utils` | clipboard/open helpers used by the shell |
| Nautilus, pavucontrol | `nautilus`, `pavucontrol` | file manager / audio mixer |
| qdirstat | `qdirstat` | disk usage tool |

### Communication, media & hobbies

| App | Install | Notes |
|-----|---------|-------|
| Slick (Slack client mod) | `slick` (COPR `echolive/slick`) | provides `x-scheme-handler/slack` |
| Teams for Linux | `com.github.IsmaelMartinez.teams_for_linux` (Flatpak) | MIME handler in `mimeapps.list` |
| Spotify | `com.spotify.Client` (Flatpak) | listed in README |
| Signal | `org.signal.Signal` (Flatpak) | installed on the current machine |
| Discord / Slack | `discord`, `slack` (RPM) | Terra has Discord; Slack is the official RPM |
| Steam | `steam` (Terra) + `steam-devices` | listed in README |
| Tor Browser | `torbrowser-launcher` | listed in README |
| LibreOffice / GIMP | `libreoffice`, `gimp` | office / image editing |
| Spek | `cc.spek.Spek` (Flatpak) | audio spectrum analyzer |
| Sober | `org.vinegarhq.Sober` (Flatpak) | Roblox runtime |
| OrcaSlicer | `com.orcaslicer.OrcaSlicer` (Flatpak) | also registers the `bambustudio*` scheme handlers |
| Lunar Client | official Lunar Client launcher (AppImage) | only if you still play; provides `lunarclient.desktop` |
| Affinity / Autodesk Fusion | AffinityOnLinux / Wine tooling | provides `Affinity.desktop`, `adskidmgr-opener.desktop`, `wine-extension-*` |

### Fonts

Alacritty asks for **JetBrainsMono Nerd Font Mono**:

```bash
# Terra carries the Nerd Font build
sudo dnf install nerd-fonts.jetbrains-mono

# Fallback: plain JetBrains Mono + the Noto families
sudo dnf install jetbrains-mono-fonts google-noto-sans-fonts \
                 google-noto-color-emoji-fonts
```

---

## Development

### Toolchain / CLI

| Tool | Install | Referenced by |
|------|---------|---------------|
| OpenCode | `opencode` (COPR) or curl installer, lands in `~/.opencode/bin` | `conf.d/opencode.fish`, shell completions |
| terminal-wakatime | `pip install --user terminal-wakatime`, lands in `~/.wakatime` | `config.fish` |
| rustup | `rustup` / rustup.rs installer | `conf.d/rustup.fish` sources `~/.cargo/env.fish` |
| Node + global npm bin | `nodejs npm`; `npm config set prefix ~/.npm-global` | `config.fish` prepends `~/.npm-global/bin` |
| JDK 25 (for jdtls) | `java-25-openjdk-*` or a Temurin tarball | `zed/settings.json` `JAVA_HOME=~/.local/jdks/jdk-25.0.5.1+2` |
| Git, compilers, CLI | `git curl wget htop ripgrep fd-find jq vim neovim gcc gcc-c++ make cmake python3 golang` | general dev environment |

### Coding apps & agents

| App | Install | Notes |
|-----|---------|-------|
| Zed | `dev.zed.Zed` (Flatpak) / `zed-editor` (RPM) | `dotfiles/zed/*`, `Super+Z` |
| Zed extensions | auto-install | `hackatime` auto-installs from `settings.json` |
| Claude Code | `npm install -g @anthropic-ai/claude-code` | provides `claude-code-url-handler.desktop` |
| T3 Code | T3 Code release/installer | provides `com.t3tools.T3Code.desktop` |
| OpenCode | see toolchain table | agent/completions wired into fish |

---

## Notes

- `mangowm`, `steam`, and the Nerd Font packages live in **Terra**; enable that
  repo first.
- Noctalia replaces the old waybar/fuzzel/mako/waypaper tools — don't install
  those on a new machine.
- `dotfiles/applications/dev.slick.Slick.desktop` is a reference copy; the Slick
  package installs the real entry in `/usr/share/applications`.
- The lunarclient/OrcaSlicer/T3 Code/Claude Code associations are cosmetic until
  the matching app is installed.
