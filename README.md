# sweet-Gnome-MacTahoe

Reproducible macOS Tahoe-style **Arch Linux + GNOME (Wayland)** desktop configuration built on [`vinceliuice/MacTahoe-gtk-theme`](https://github.com/vinceliuice/MacTahoe-gtk-theme), [`MacTahoe-icon-theme`](https://github.com/vinceliuice/MacTahoe-icon-theme), and [`WhiteSur-cursors`](https://github.com/vinceliuice/WhiteSur-cursors).

## What Is Included

- **Theme & Shell:** `MacTahoe-Dark` (blur + libadwaita GTK4 + Apple panel icon) and MacTahoe day/night wallpapers.
- **Dock & Blur:** `Dash to Dock` (`Liquid Glass` pipeline, single running `DOT`, hidden mounts/trash/separator) + `Blur my Shell` (`enable-all=true`, `dynamic-opacity=false` so focused GTK4/libadwaita apps keep real backdrop blur).
- **Cursor:** `WhiteSur-cursors` (`30px`) with `~/.icons/default/index.theme` and Flatpak `--filesystem=~/.icons:ro` (avoids invisible `crosshair`/`pointer` SVGs).
- **Fonts:** `Inter` (`10`/`11`) + `JetBrainsMono Nerd Font` (`11`).
- **Apps:** GTK3/GTK4 dark settings, Flatpak GTK3 theme, Firefox theme, VS Code (`native` titlebar), Kitty (`mactahoe-dark.conf`), Fish + Fastfetch (`macos.jsonc`).
- **macOS-style Keybindings:** `Super+Space` (Search Light Spotlight), `Super+E` (Nautilus), `Super+Enter` (GNOME Console `kgx`), `Super+,` (Settings), `Ctrl+Shift+Esc` (System Monitor), `Super+Tab` (App Switcher), `Ctrl+Up` (Overview), `Shift+Super+3/4/5` (Screenshots).

## Fresh Install Usage

```bash
git clone https://github.com/sweetvn04/sweetvn-gnome-macTahoe.git
cd sweetvn-gnome-macTahoe
chmod +x setup.sh
./setup.sh
```

> **Note:** On a brand-new machine, install the GNOME extensions listed in [`extensions.txt`](extensions.txt) using **Extension Manager** (or `gext`), then run `./setup.sh` again (or log out and log back in) so `Dash to Dock`, `Blur my Shell`, and `Compiz windows effect` settings apply cleanly.

## Structure

- [`setup.sh`](setup.sh) — automated backup + install + restore script (`--skip-packages` supported)
- [`packages.txt`](packages.txt) — Arch Linux packages (`pacman`)
- [`extensions.txt`](extensions.txt) — GNOME Shell extension UUIDs
- [`dconf/`](dconf/) — sanitized GNOME `desktop`, `shell`, and `media-keys` dumps
- [`configs/`](configs/) — GTK, Kitty, Fish, Fastfetch, VS Code, and default cursor configs
