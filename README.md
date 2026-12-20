# helix-yazi

Helix + Yazi setup: Ferra theme for both, glow-rendered Markdown previews in
Yazi, Helix's built-in file explorer, and the official Yazi "file tree picker
in Helix" recipe (`C-y`).

Only configuration and a small `install.sh` live here; there are no custom
helper scripts or plugins.

## What is in the repo

- `helix/config.toml` — Helix settings: `ferra` theme, always-on bufferline,
  scrolloff, bordered popups, built-in file explorer on `C-e`/`Space e`, the
  official Yazi picker recipe on `C-y`, tab keys (`C-t`, `A-t`, `A-w`, also
  under `Space t/n/x`), and `F1` for the cheat sheet.
- `helix/cheatsheet.md` — one-page Helix + Yazi key cheat sheet, opened with
  `F1` in Helix.
- `yazi/yazi.toml` — opens files in Helix (`edit` opener: `hx %s`) and previews
  `*.md`/`*.markdown` with `glow` through the official `piper` plugin.
- `yazi/theme.toml` — Ferra colors for Yazi plus a minimal set of
  Ferra-colored Nerd Font icons (edit the `[icon]` section to taste).
- `yazi/keymap.toml` — `Enter`/`o` enter a folder or open a file in Helix via
  the official `smart-enter` plugin.
- `yazi/init.lua` — `smart-enter` option: selected files open together as
  Helix tabs.
- `yazi/package.toml` — pins the two official plugins from
  `github.com/yazi-rs/plugins` (`smart-enter`, `piper`) by commit.
- `install.sh` — installs dependencies and links the configs.

## Install

### macOS (business laptop)

Requires [Homebrew](https://brew.sh). Clone the repo and run the installer:

```sh
git clone git@github.com:psouranis/helix-yazi.git ~/helix-yazi
cd ~/helix-yazi
./install.sh
```

`install.sh` runs:

```sh
brew install helix yazi glow
brew install --cask font-symbols-only-nerd-font
```

then symlinks `helix/config.toml`, `helix/cheatsheet.md` and the `yazi/` files
into `~/.config/` and runs `ya pkg install` to fetch the pinned plugins.
Existing config files that differ are backed up as `*.bak`.

If Homebrew is not available, install Helix, Yazi (`yazi` and `ya`), `glow`
and the Symbols Nerd Font by hand, put `hx`, `yazi`, `ya` and `glow` on PATH,
and run the linking part by hand (same symlinks as above) plus
`cd ~/.config/yazi && ya pkg install`.

### Linux

Requires `hx`, `yazi`, `ya`, `glow` and the Symbols Nerd Font in your font
config. Then `./install.sh`.

## Keys

Discover them without memorizing:

- **Which-key:** press a prefix and pause (`Space`, `g`, `C-w`, `z`, `m`, `[`,
  `]`) — Helix shows the available follow-up keys with descriptions.
- **Command palette:** `Space ?` fuzzy-searches every command with its
  bindings and description; `Enter` runs it.
- **`F1`:** opens `helix/cheatsheet.md` (this repo) as a tab in Helix.
- **Yazi:** `~` or `F1` shows its full keymap help; prefixes also pop up
  which-key menus.

Helix:

- `C-y` — open Yazi (starting at the current file) to pick files; the chosen
  file(s) open in this Helix. `Enter` picks; `q` quits without picking.
- `C-e` — Helix's built-in file explorer for the current file's folder.
- `Space e` / `Space E` — built-in file explorer at workspace root / current
  buffer's folder. `Space f` / `Space F` — file picker (workspace / current
  folder). All have a preview pane.
- `C-t` / `Space t` — tab (buffer) picker; `A-t` / `Space n` — new scratch tab;
  `A-w` / `Space x` — close current tab. `gn`/`gp` cycle tabs, `Space b` picks
  one, `:bc` closes a buffer.
- `C-w v` / `C-w s` — vertical / horizontal split; `C-w h/j/k/l` move between
  splits; `C-w q` closes a split.
- `C-s` — write, `Esc` — collapse selection.
- `F1` — this repo's cheat sheet tab.

Yazi:

- `Enter` / `o` — enter a folder, or open a file in Helix (blocking: quit
  Helix to come back to Yazi).
- `Space` — select multiple files; `Enter` opens them all in Helix.
- `z` — jump with fzf; `Z` — jump with zoxide; `s`/`S` — search by name
  (fd) / content (rg).

## Plugins and dependencies

- Yazi plugins: `smart-enter` and `piper`, both from the official
  `yazi-rs/plugins` repository, pinned in `yazi/package.toml` and installed
  by `ya pkg install`.
- `glow` (charmbracelet/glow) renders Markdown in Yazi's preview via `piper`.
- Symbols Nerd Font (ryanoasis/nerd-fonts) provides the icon glyphs.

## Notes

- The installer uses symlinks, so edits to `~/.config/helix/config.toml` or
  `~/.config/yazi/*` edit the files in this repo; commit and push to reuse
  them.
- Icons: Yazi's `[icon]` section in `yazi/theme.toml` replaces the default
  rainbow icon lists with a small Ferra-colored set. Add or remove entries
  there to change glyphs/colors.
- Helix language servers are not included; add a
  `~/.config/helix/languages.toml` for your languages if needed.
