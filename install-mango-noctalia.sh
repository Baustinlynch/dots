#!/usr/bin/env bash
#
# install-mango-noctalia.sh
#
# Rebuilds the Baustinlynch/dots desktop on Fedora:
#   - MangoWM (Wayland compositor, from the Terra repo)
#   - Noctalia desktop shell
#   - the day-to-day (non-dev) apps from the repo's FEDORA_SETUP.md
#   - symlinked dotfiles from https://github.com/Baustinlynch/dots
#
# Usage:
#   ./install-mango-noctalia.sh                 # core + day-to-day apps
#   ./install-mango-noctalia.sh --no-apps       # core desktop only
#   ./install-mango-noctalia.sh --with-dev      # also install dev tools
#   ./install-mango-noctalia.sh --skip-packages # only (re)link dotfiles
#   ./install-mango-noctalia.sh --list          # show package groups
#   ./install-mango-noctalia.sh --dry-run
#
set -euo pipefail

REPO_URL="https://github.com/Baustinlynch/dots.git"
DOTS_DIR="$HOME/dots"
PROFILE="laptop"
DO_PACKAGES=1
WITH_APPS=1
WITH_DEV=0
DRY_RUN=0
FEDORA_VER="$(rpm -E %fedora 2>/dev/null || echo 45)"

# ---------------------------------------------------------------- package sets

# Compositor, shell, portals, terminal, and things the dotfiles call directly.
CORE_PACKAGES=(
  mangowm
  noctalia
  alacritty
  fish
  mate-polkit                 # /usr/libexec/polkit-mate-authentication-agent-1 (mango config)
  xorg-x11-server-Xwayland    # X11 apps (Steam etc.)
  xdg-desktop-portal
  xdg-desktop-portal-gtk
  xdg-desktop-portal-wlr        # screen sharing on wlroots/Mango
  xdg-utils
  wl-clipboard
  brightnessctl
  playerctl
  wtype
  gnome-keyring
  git
  curl
  fontconfig
  jetbrains-mono-fonts
  google-noto-sans-fonts
  google-noto-sans-cjk-fonts
  google-noto-color-emoji-fonts
)

# Day-to-day GUI/CLI apps from FEDORA_SETUP.md, excluding development tools.
APP_PACKAGES=(
  zen-browser                 # COPR sneexy/zen-browser
  torbrowser-launcher         # Tor Browser
  discord                     # Terra
  signal-desktop              # Terra
  steam                       # RPM Fusion nonfree
  nautilus
  pavucontrol
  qalculate-gtk
  qdirstat
  rpi-imager
  btop
  hyfetch
  fastfetch                   # hyfetch's render backend (macchina is unpackaged)
)

APP_FLATPAKS=(
  com.slack.Slack
  md.obsidian.Obsidian
  com.github.IsmaelMartinez.teams_for_linux
  com.spotify.Client
)

# Optional dev tooling, only with --with-dev.
DEV_PACKAGES=(
  opencode                    # COPR sureclaw/opencode
  gcc
  make
  cmake
  python3
  nodejs
  golang
  rustup
  neovim
  vim
  ripgrep
  fd-find
  jq
  htop
)

DEV_FLATPAKS=(
  dev.zed.Zed                 # matches the Super+Z flatpak keybind
)

if [[ -t 1 ]]; then
  C_BLUE=$'\033[1;34m'; C_YELLOW=$'\033[1;33m'; C_RED=$'\033[1;31m'; C_OFF=$'\033[0m'
else
  C_BLUE=""; C_YELLOW=""; C_RED=""; C_OFF=""
fi

log()  { printf '%s==>%s %s\n' "$C_BLUE" "$C_OFF" "$*"; }
warn() { printf '%s!!%s %s\n' "$C_YELLOW" "$C_OFF" "$*" >&2; }
die()  { printf '%sxx%s %s\n' "$C_RED" "$C_OFF" "$*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Rebuild the Baustinlynch/dots desktop (MangoWM + Noctalia) on Fedora.

Usage:
  ./install-mango-noctalia.sh                  core + day-to-day apps
  ./install-mango-noctalia.sh --no-apps        core desktop only
  ./install-mango-noctalia.sh --with-dev       also install dev tools
  ./install-mango-noctalia.sh --skip-packages  only (re)link dotfiles
  ./install-mango-noctalia.sh --list           show package groups
  ./install-mango-noctalia.sh --dry-run        print what would happen
  ./install-mango-noctalia.sh --dir ~/src/dots clone somewhere else

Options:
  --profile <laptop|desktop>  machine overlay to select (default: laptop)
  --dir <path>                dotfiles clone location (default: ~/dots)
  --no-apps                   skip the day-to-day app set
  --with-dev                  add the dev tool set
  --skip-packages             do not touch dnf/flatpak
  --list                      print package groups and exit
  --dry-run                   do not change anything
  -h, --help                  show this help
EOF
  exit 0
}

list_packages() {
  printf 'Core:\n';  printf '  %s\n' "${CORE_PACKAGES[@]}"
  if (( WITH_APPS )); then
    printf '\nDay-to-day (dnf):\n';   printf '  %s\n' "${APP_PACKAGES[@]}"
    printf '\nDay-to-day (flatpak):\n'; printf '  %s\n' "${APP_FLATPAKS[@]}"
  else
    printf '\nDay-to-day apps: (disabled with --no-apps)\n'
  fi
  if (( WITH_DEV )); then
    printf '\nDev (dnf):\n';     printf '  %s\n' "${DEV_PACKAGES[@]}"
    printf '\nDev (flatpak):\n'; printf '  %s\n' "${DEV_FLATPAKS[@]}"
  fi
  exit 0
}

while (( $# )); do
  case "$1" in
    --profile)       PROFILE="${2:?--profile needs laptop or desktop}"; shift 2 ;;
    --dir)           DOTS_DIR="${2:?--dir needs a path}"; shift 2 ;;
    --no-apps)       WITH_APPS=0; shift ;;
    --with-dev)      WITH_DEV=1; shift ;;
    --skip-packages) DO_PACKAGES=0; shift ;;
    --list)          list_packages ;;
    --dry-run)       DRY_RUN=1; shift ;;
    -h|--help)       usage ;;
    *)               die "Unknown option: $1 (try --help)" ;;
  esac
done

[[ "$PROFILE" == "laptop" || "$PROFILE" == "desktop" ]] \
  || die "Unknown profile '$PROFILE' (use laptop or desktop)"

DOTS_DIR="$(realpath -m -- "$DOTS_DIR")"

run() {
  if (( DRY_RUN )); then
    printf '  [dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

# ---------------------------------------------------------------- link helpers

BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"

backup_path() {
  local dest="$1" rel
  if [[ "$dest" == "$HOME/"* ]]; then
    rel="${dest#"$HOME/"}"
  else
    rel="external/${dest#/}"
  fi
  if (( DRY_RUN )); then
    printf '  [dry-run] back up %s -> %s/%s\n' "$dest" "$BACKUP_DIR" "$rel"
    return 0
  fi
  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  mv "$dest" "$BACKUP_DIR/$rel"
  warn "backed up $dest -> $BACKUP_DIR/$rel"
}

# link_path <target> <destination>
link_path() {
  local target="$1" dest="$2"

  if [[ -L "$dest" && "$(readlink "$dest")" == "$target" ]]; then
    log "already linked: $dest"
    return 0
  fi

  if (( DRY_RUN )); then
    printf '  [dry-run] link %s -> %s\n' "$dest" "$target"
    return 0
  fi

  [[ -e "$target" ]] || die "Link target does not exist: $target"

  if [[ -e "$dest" || -L "$dest" ]]; then
    backup_path "$dest"
  fi

  mkdir -p "$(dirname "$dest")"
  ln -s "$target" "$dest"
  log "linked $dest -> $target"
}

# copy_path <source> <destination>
copy_path() {
  local src="$1" dest="$2"

  if (( DRY_RUN )); then
    printf '  [dry-run] copy %s -> %s\n' "$src" "$dest"
    return 0
  fi

  [[ -e "$src" ]] || die "Copy source does not exist: $src"

  if [[ -e "$dest" ]] && cmp -s "$src" "$dest"; then
    log "already up to date: $dest"
    return 0
  fi

  if [[ -e "$dest" ]]; then
    backup_path "$dest"
  fi

  mkdir -p "$(dirname "$dest")"
  cp -f "$src" "$dest"
  log "copied $src -> $dest"
}

# ---------------------------------------------------------------- preflight

log "Checking system"
[[ $EUID -ne 0 ]] || die "Do not run this as root; it will use sudo when needed."

if (( DO_PACKAGES )); then
  [[ -r /etc/fedora-release ]] || die "This script expects Fedora (no /etc/fedora-release found). Use --skip-packages to only link dotfiles."
  command -v dnf >/dev/null || die "dnf not found."
  command -v sudo >/dev/null || die "sudo not found."
  if (( DRY_RUN )); then
    printf '  [dry-run] sudo -v\n'
  else
    sudo -v || die "sudo authentication failed."
  fi
fi

# ---------------------------------------------------------------- repos

if (( DO_PACKAGES )); then
  log "Enabling RPM Fusion (Steam, codecs)"
  run sudo dnf install -y \
    "https://download1.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VER}.noarch.rpm" \
    "https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VER}.noarch.rpm"

  if rpm -q terra-release >/dev/null 2>&1; then
    log "Terra already enabled"
  else
    log "Enabling Terra (MangoWM, Discord, Signal)"
    # Bootstrap with a throwaway id so a later terra-release install (which
    # defines the real "terra" repo id) does not collide with it.
    run sudo dnf install -y --nogpgcheck \
      --repofrompath "terra-bootstrap,https://repos.fyralabs.com/terra${FEDORA_VER}" \
      terra-release
  fi

  if (( WITH_APPS )); then
    log "Enabling Flathub"
    run sudo dnf install -y flatpak
    run flatpak remote-add --if-not-exists --user flathub \
      https://dl.flathub.org/repo/flathub.flatpakrepo

    if dnf -q copr list 2>/dev/null | grep -qF 'sneexy/zen-browser'; then
      log "zen-browser COPR already enabled"
    else
      log "Enabling zen-browser COPR"
      run sudo dnf copr enable -y sneexy/zen-browser
    fi
  fi

  if (( WITH_DEV )); then
    if dnf -q copr list 2>/dev/null | grep -qF 'sureclaw/opencode'; then
      log "opencode COPR already enabled"
    else
      log "Enabling opencode COPR"
      run sudo dnf copr enable -y sureclaw/opencode
    fi
  fi
fi

# ---------------------------------------------------------------- packages

if (( DO_PACKAGES )); then
  DNF_PACKAGES=("${CORE_PACKAGES[@]}")
  (( WITH_APPS )) && DNF_PACKAGES+=("${APP_PACKAGES[@]}")
  (( WITH_DEV ))  && DNF_PACKAGES+=("${DEV_PACKAGES[@]}")

  # Steam is 32-bit, so it pulls i686 builds of shared libraries. If dnf picks
  # a newer i686 fontconfig than the installed x86_64 one, the two packages'
  # identical doc files are compared across versions and the transaction aborts
  # ("file ... conflicts with file from package fontconfig"). Keep both arches
  # on the same build before installing anything.
  if (( WITH_APPS )); then
    log "Syncing multilib fontconfig (Steam dependency)"
    run sudo dnf upgrade -y fontconfig
  fi

  log "Installing ${#DNF_PACKAGES[@]} packages"
  run sudo dnf install -y "${DNF_PACKAGES[@]}"

  FLATPAKS=()
  (( WITH_APPS )) && FLATPAKS+=("${APP_FLATPAKS[@]}")
  (( WITH_DEV ))  && FLATPAKS+=("${DEV_FLATPAKS[@]}")

  if (( ${#FLATPAKS[@]} )); then
    log "Installing ${#FLATPAKS[@]} Flatpak apps"
    run flatpak install -y --user --noninteractive flathub "${FLATPAKS[@]}"
  fi
else
  log "Skipping package installation (--skip-packages)"
fi

# ---------------------------------------------------------------- dotfiles

if [[ -d "$DOTS_DIR/.git" ]]; then
  log "Updating dotfiles in $DOTS_DIR"
  if (( DRY_RUN )); then
    printf '  [dry-run] git -C %s pull --ff-only\n' "$DOTS_DIR"
  elif ! git -C "$DOTS_DIR" pull --ff-only; then
    warn "Could not fast-forward $DOTS_DIR; continuing with the current checkout."
  fi
elif [[ -e "$DOTS_DIR" ]]; then
  die "$DOTS_DIR exists but is not a git clone. Move it away or pass --dir."
else
  log "Cloning dotfiles into $DOTS_DIR"
  run git clone "$REPO_URL" "$DOTS_DIR"
fi

if [[ "$DOTS_DIR" != "$HOME/dots" ]]; then
  warn "Noctalia's machine profiles include '~/dots/dotfiles/noctalia/shared.toml'."
  warn "Because --dir is $DOTS_DIR, that include will not resolve. Either keep the"
  warn "clone at ~/dots or edit dotfiles/noctalia/machines/*.toml."
fi

log "Linking configs (profile: $PROFILE)"

# Directory symlinks: edits in the repo apply live.
for app in alacritty btop zed obsidian fish mango; do
  link_path "$DOTS_DIR/dotfiles/$app" "$HOME/.config/$app"
done

# Single-file symlinks.
link_path "$DOTS_DIR/dotfiles/hyfetch.json" "$HOME/.config/hyfetch.json"
link_path "$DOTS_DIR/dotfiles/mimeapps.list" "$HOME/.config/mimeapps.list"

# Machine overlays (symlinks live inside the repo, as the repo expects).
link_path "$DOTS_DIR/dotfiles/mango/machines/$PROFILE.conf" \
          "$DOTS_DIR/dotfiles/mango/machine.conf"
link_path "$DOTS_DIR/dotfiles/alacritty/machines/$PROFILE.toml" \
          "$DOTS_DIR/dotfiles/alacritty/machine.toml"

# Noctalia: curated config + GUI-managed state file (Noctalia writes through
# symlinks, so pre-linking is safe).
link_path "$DOTS_DIR/dotfiles/noctalia/machines/$PROFILE.toml" \
          "$HOME/.config/noctalia/config.toml"
link_path "$DOTS_DIR/dotfiles/noctalia/settings.toml" \
          "$HOME/.local/state/noctalia/settings.toml"

# kbdlight: MacBook keyboard-backlight animations. Laptop profile on Apple
# hardware only — the desktop has no smc::kbd_backlight LED to drive. The app
# source lives in its own repo (Baustinlynch/kbdlight); dots tracks only its
# settings (dotfiles/kbdlight/config.json, installed above as a dir symlink).
if [[ "$PROFILE" == "laptop" && -e /sys/class/leds/smc::kbd_backlight/brightness ]]; then
  link_path "$DOTS_DIR/dotfiles/kbdlight" "$HOME/.config/kbdlight"
  log "Installing kbdlight (https://github.com/Baustinlynch/kbdlight)"
  KBDLIGHT_DIR="$HOME/kbdlight"
  if [[ -d "$KBDLIGHT_DIR/.git" ]]; then
    if (( DRY_RUN )); then
      printf '  [dry-run] git -C %s pull --ff-only\n' "$KBDLIGHT_DIR"
    elif ! git -C "$KBDLIGHT_DIR" pull --ff-only; then
      warn "Could not fast-forward $KBDLIGHT_DIR; continuing with the current checkout."
    fi
  elif [[ -e "$KBDLIGHT_DIR" ]]; then
    warn "$KBDLIGHT_DIR exists and is not a git clone; skipping kbdlight install."
  else
    run git clone https://github.com/Baustinlynch/kbdlight.git "$KBDLIGHT_DIR"
  fi
  if [[ -x "$KBDLIGHT_DIR/install.sh" ]]; then
    if (( DRY_RUN )); then
      printf '  [dry-run] %s/install.sh\n' "$KBDLIGHT_DIR"
    else
      bash "$KBDLIGHT_DIR/install.sh" \
        || warn "kbdlight install failed; re-run $KBDLIGHT_DIR/install.sh to retry."
    fi
  fi
elif [[ "$PROFILE" == "laptop" ]]; then
  log "Skipping kbdlight (no smc::kbd_backlight LED on this machine)"
fi

# Portal routing is a plain copy, per the repo (not a symlink).
copy_path "$DOTS_DIR/dotfiles/mango/mango-portals.conf" \
          "$HOME/.config/xdg-desktop-portal/mango-portals.conf"

# ---------------------------------------------------------------- validate

if command -v mango >/dev/null; then
  log "Validating Mango config"
  if (( DRY_RUN )); then
    printf '  [dry-run] mango -c %s -p\n' "$DOTS_DIR/dotfiles/mango/config.conf"
  elif ! mango -c "$DOTS_DIR/dotfiles/mango/config.conf" -p >/dev/null; then
    warn "Mango config validation reported problems (see above)."
  fi
fi

if command -v noctalia >/dev/null; then
  log "Validating Noctalia config"
  if (( DRY_RUN )); then
    printf '  [dry-run] noctalia config validate\n'
  elif ! noctalia config validate; then
    warn "Noctalia config validation reported problems (see above)."
  fi
fi

# ---------------------------------------------------------------- summary

cat <<EOF

Done.

Next steps:
  1. Log out (or reboot).
  2. At the GDM login screen, click the gear icon and choose "Mango".
  3. Log in. Noctalia starts automatically (exec_once=noctalia in the config).

Keybinds from your config:
  Super+Return       alacritty
  Super+Space        Noctalia launcher
  Super+S            Noctalia control center
  Super+Shift+,      Noctalia settings
  Super+Q            close window
  Super+Shift+E      quit Mango
  Super+1..9         switch tag
  Super+W            cycle layout

Notes:
  - Existing configs that were replaced are in: $BACKUP_DIR
  - Super+Z and Super+O use "flatpak run ...", so install those flatpaks
    (--with-dev adds Zed; Obsidian is part of the app set).
  - Super+B spawns "zen-browser" and the calculator key spawns
    "qalculate-gtk"; both come from PATH now, so the config is portable.
  - On the laptop/MacBook profile the installer also clones
    Baustinlynch/kbdlight to ~/kbdlight and installs it (app, service,
    Noctalia widget/panel, udev rules); its settings are symlinked from
    dotfiles/kbdlight/. Check with: ~/.local/bin/kbdlight --status

EOF
