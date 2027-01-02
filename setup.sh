#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="${HOME}/.local/share/sweet-gnome-mactahoe-src"
BACKUP_DIR="${HOME}/.local/share/sweet-gnome-mactahoe-backup-$(date +%Y%m%d-%H%M%S)"
SKIP_PACKAGES="false"

for arg in "$@"; do
  case "${arg}" in
    --skip-packages)
      SKIP_PACKAGES="true"
      ;;
    -h|--help)
      cat <<'EOF'
Usage: ./setup.sh [--skip-packages]

Reproduces the sweet-Gnome-MacTahoe desktop setup on Arch Linux + GNOME.
  --skip-packages   Skip sudo pacman package installation
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: ${arg}" >&2
      exit 1
      ;;
  esac
done

log() { printf '\n==> %s\n' "$1"; }

clone_or_pull() {
  local url="$1"
  local dir="$2"
  if [[ -d "${dir}/.git" ]]; then
    git -C "${dir}" pull --ff-only
  else
    git clone --depth=1 "${url}" "${dir}"
  fi
}

log "Backing up existing configs and dconf to ${BACKUP_DIR}"
mkdir -p "${BACKUP_DIR}"
dconf dump / > "${BACKUP_DIR}/dconf-all.ini" || true
for path in \
  "${HOME}/.config/gtk-3.0" \
  "${HOME}/.config/gtk-4.0" \
  "${HOME}/.config/kitty" \
  "${HOME}/.config/fish" \
  "${HOME}/.config/fastfetch" \
  "${HOME}/.config/Code - OSS/User/settings.json"
do
  if [[ -e "${path}" ]]; then
    cp -a "${path}" "${BACKUP_DIR}/"
  fi
done

if [[ "${SKIP_PACKAGES}" == "false" ]]; then
  if command -v pacman >/dev/null 2>&1; then
    log "Installing required Arch packages (requires sudo)"
    mapfile -t PKGS < <(grep -vE '^\s*(#|$)' "${REPO_DIR}/packages.txt")
    sudo pacman -S --needed --noconfirm "${PKGS[@]}"
  else
    log "pacman not found; skipping package install"
  fi
fi

log "Fetching MacTahoe themes, icons, and WhiteSur cursors"
mkdir -p "${SRC_DIR}"
clone_or_pull "https://github.com/vinceliuice/MacTahoe-gtk-theme.git" "${SRC_DIR}/MacTahoe-gtk-theme"
clone_or_pull "https://github.com/vinceliuice/MacTahoe-icon-theme.git" "${SRC_DIR}/MacTahoe-icon-theme"
clone_or_pull "https://github.com/vinceliuice/WhiteSur-cursors.git" "${SRC_DIR}/WhiteSur-cursors"

log "Installing MacTahoe GTK + GNOME Shell + libadwaita theme"
(
  cd "${SRC_DIR}/MacTahoe-gtk-theme"
  ./install.sh -b -l -c dark -o normal --shell -i apple
  mkdir -p "${HOME}/.local/share/gnome-background-properties"
  ./wallpaper/install-gnome-backgrounds.sh
)

log "Installing MacTahoe icons and WhiteSur cursors"
(
  cd "${SRC_DIR}/MacTahoe-icon-theme"
  ./install.sh -t default
)
(
  cd "${SRC_DIR}/WhiteSur-cursors"
  ./install.sh
)

log "Applying app and GTK configs"
mkdir -p "${HOME}/.config/gtk-3.0" "${HOME}/.config/gtk-4.0" "${HOME}/.icons/default" \
  "${HOME}/.config/kitty/themes" "${HOME}/.config/fish/functions" \
  "${HOME}/.config/fastfetch" "${HOME}/.config/Code - OSS/User"

if [[ -f "${HOME}/.config/gtk-3.0/gtk.css" ]]; then
  mv -n "${HOME}/.config/gtk-3.0/gtk.css" "${HOME}/.config/gtk-3.0/gtk.css.pre-mactahoe" || true
fi

cp -a "${REPO_DIR}/configs/gtk-3.0/settings.ini" "${HOME}/.config/gtk-3.0/settings.ini"
cp -a "${REPO_DIR}/configs/gtk-4.0/settings.ini" "${HOME}/.config/gtk-4.0/settings.ini"
cp -a "${REPO_DIR}/configs/icons-default/index.theme" "${HOME}/.icons/default/index.theme"
cp -a "${REPO_DIR}/configs/kitty/kitty.conf" "${HOME}/.config/kitty/kitty.conf"
cp -a "${REPO_DIR}/configs/kitty/themes/mactahoe-dark.conf" "${HOME}/.config/kitty/themes/mactahoe-dark.conf"
cp -a "${REPO_DIR}/configs/fish/config.fish" "${HOME}/.config/fish/config.fish"
cp -a "${REPO_DIR}/configs/fish/functions/fish_greeting.fish" "${HOME}/.config/fish/functions/fish_greeting.fish"
cp -a "${REPO_DIR}/configs/fastfetch/macos.jsonc" "${HOME}/.config/fastfetch/macos.jsonc"
cp -a "${REPO_DIR}/configs/vscode/settings.json" "${HOME}/.config/Code - OSS/User/settings.json"

D2D_DIR="${HOME}/.local/share/gnome-shell/extensions/dash-to-dock@micxgx.gmail.com"
if [[ -d "${D2D_DIR}" ]]; then
  log "Fixing Dash to Dock stylesheet and hiding vertical separator"
  (cd "${SRC_DIR}/MacTahoe-gtk-theme" && ./tweaks.sh -d) || true
  if [[ -f "${D2D_DIR}/stylesheet.css.bak" && ! -f "${D2D_DIR}/stylesheet.css" ]]; then
    cp -a "${D2D_DIR}/stylesheet.css.bak" "${D2D_DIR}/stylesheet.css"
  fi
  if [[ -f "${D2D_DIR}/stylesheet.css" ]]; then
    python3 - "${D2D_DIR}/stylesheet.css" <<'PY'
import re, sys
path = sys.argv[1]
text = open(path, 'r', encoding='utf-8').read()
updated = re.sub(
    r'(#dashtodockContainer\.bottom\s+#dash\s+\.dash-separator\s*\{)[^}]*(\})',
    r'\1\n    background-color: transparent;\n    margin: 0;\n    width: 0;\n    height: 0;\n    margin-bottom: 0; \2',
    text,
    count=1,
)
if updated != text:
    open(path, 'w', encoding='utf-8').write(updated)
PY
  fi
fi

if command -v flatpak >/dev/null 2>&1; then
  log "Connecting MacTahoe GTK3 theme and cursors to Flatpak"
  (cd "${SRC_DIR}/MacTahoe-gtk-theme" && ./tweaks.sh -F -c dark -o normal) || true
  flatpak override --user --filesystem=~/.icons:ro
fi

if command -v firefox >/dev/null 2>&1 && ! pgrep -x firefox >/dev/null 2>&1; then
  if [[ -d "${HOME}/.config/mozilla/firefox" || -d "${HOME}/.mozilla/firefox" ]]; then
    log "Installing MacTahoe Firefox theme"
    (cd "${SRC_DIR}/MacTahoe-gtk-theme" && ./tweaks.sh -f) || true
  fi
fi

log "Installing Search Light (sophiedkk fork for GNOME 51)"
clone_or_pull "https://github.com/sophiedkk/search-light.git" "${SRC_DIR}/search-light"
(
  cd "${SRC_DIR}/search-light"
  make install-zip
)

log "Installing missing GNOME extensions if gext is available"
MISSING_EXTS=()
while IFS= read -r uuid; do
  [[ -z "${uuid}" || "${uuid}" =~ ^# ]] && continue
  if ! gnome-extensions info "${uuid}" >/dev/null 2>&1; then
    if command -v gext >/dev/null 2>&1; then
      gext install "${uuid}" || MISSING_EXTS+=("${uuid}")
    else
      MISSING_EXTS+=("${uuid}")
    fi
  fi
done < "${REPO_DIR}/extensions.txt"

log "Loading dconf settings"
sed "s|__HOME__|${HOME}|g" "${REPO_DIR}/dconf/desktop.ini" | dconf load /org/gnome/desktop/
dconf load /org/gnome/shell/ < "${REPO_DIR}/dconf/shell.ini"
dconf load /org/gnome/settings-daemon/plugins/media-keys/ < "${REPO_DIR}/dconf/media-keys.ini"

log "Done!"
if [[ "${#MISSING_EXTS[@]}" -gt 0 ]]; then
  echo "Install these extensions via Extension Manager, then log out and log back in:"
  printf '  - %s\n' "${MISSING_EXTS[@]}"
else
  echo "All extensions are present. Log out and log back in once to finish applying."
fi
