#!/bin/sh
# Install the Helix + Yazi setup from this repo.
# macOS: installs helix, yazi (yazi + ya), glow and the Symbols Nerd Font with
# Homebrew, then links the configs. Linux: expects hx, yazi, ya and glow on
# PATH (plus the Symbols Nerd Font), then links the configs. On both, tools.sh
# adds the debuggers, and on Linux the language servers.
set -eu

repo=$(CDPATH= cd "$(dirname "$0")" && pwd)

case "$(uname -s)" in
Darwin)
    brew=$(command -v brew 2>/dev/null || true)
    if [ -z "$brew" ]; then
        for p in /opt/homebrew/bin/brew /usr/local/bin/brew; do
            if [ -x "$p" ]; then
                brew=$p
                break
            fi
        done
    fi
    if [ -z "$brew" ]; then
        echo "Homebrew not found. Install it from https://brew.sh and run this again." >&2
        exit 1
    fi
    brew_dir=$(dirname "$brew")
    PATH=$brew_dir:$PATH
    export PATH
    echo "==> Homebrew: helix, yazi, glow, Symbols Nerd Font, Yazi tools, language servers"
    "$brew" install helix yazi glow fzf zoxide fd ripgrep bat ffmpeg poppler sevenzip jq lazygit
    "$brew" install rust-analyzer pyright ruff gopls shellcheck
    "$brew" install typescript-language-server vscode-langservers-extracted yaml-language-server bash-language-server taplo lua-language-server marksman
    "$brew" install golangci-lint golangci-lint-langserver delve shfmt
    "$brew" install dockerfile-language-server docker-compose-langserver
    "$brew" install typos-lsp
    "$brew" install --cask font-symbols-only-nerd-font
    "$repo/tools.sh"
    for cmd in hx yazi ya glow; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            echo "Homebrew finished, but $cmd is not on PATH ($brew_dir)." >&2
            exit 1
        fi
    done
    ;;
Linux)
    missing=
    for cmd in hx yazi ya glow; do
        command -v "$cmd" >/dev/null 2>&1 || missing="$missing $cmd"
    done
    if [ -n "$missing" ]; then
        echo "Missing:$missing." >&2
        echo "Install Helix, Yazi (yazi + ya) and glow on PATH, then run this again." >&2
        exit 1
    fi
    optional=
    for cmd in fzf zoxide fd rg bat ffmpeg pdftoppm 7z jq lazygit; do
        command -v "$cmd" >/dev/null 2>&1 || optional="$optional $cmd"
    done
    if [ -n "$optional" ]; then
        echo "Note: optional tools not found:$optional (Yazi search/jump/preview helpers)."
    fi
    "$repo/tools.sh"
    lsp=
    for cmd in rust-analyzer pyright ruff gopls \
        typescript-language-server vscode-json-language-server \
        vscode-css-language-server vscode-html-language-server \
        yaml-language-server bash-language-server taplo lua-language-server marksman \
        golangci-lint golangci-lint-langserver shellcheck shfmt dlv \
        docker-langserver docker-compose-langserver \
        typos-lsp; do
        command -v "$cmd" >/dev/null 2>&1 || lsp="$lsp $cmd"
    done
    if [ -n "$lsp" ]; then
        echo "Note: language servers, linters or debuggers not found:$lsp (Helix LSP features need them on PATH; check with 'hx --health <language>')."
    fi
    if command -v fc-list >/dev/null 2>&1 && ! fc-list 2>/dev/null | grep -qi 'Symbols Nerd Font'; then
        echo "Note: install the Symbols Nerd Font (ryanoasis/nerd-fonts) for Yazi's icons."
    fi
    ;;
*)
    echo "Unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

link() {
    src=$1
    dest=$2
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        echo "ok     $dest"
        return 0
    fi
    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        if cmp -s "$src" "$dest"; then
            rm -f "$dest"
        else
            mv "$dest" "$dest.bak"
            echo "backup $dest -> $dest.bak"
        fi
    fi
    ln -sfn "$src" "$dest"
    echo "link   $dest -> $src"
}

echo "==> Linking configs"
mkdir -p "$HOME/.config/helix" "$HOME/.config/yazi"
link "$repo/helix/config.toml" "$HOME/.config/helix/config.toml"
link "$repo/helix/languages.toml" "$HOME/.config/helix/languages.toml"
link "$repo/helix/keys.txt" "$HOME/.config/helix/keys.txt"
link "$repo/helix/themes" "$HOME/.config/helix/themes"
link "$repo/ignore" "$HOME/.ignore"
for f in yazi.toml keymap.toml init.lua package.toml; do
    link "$repo/yazi/$f" "$HOME/.config/yazi/$f"
done

echo "==> Yazi plugins and theme (official yazi-rs ones, pinned in package.toml)"
(cd "$HOME/.config/yazi" && ya pkg install)

echo "==> Yazi themes (F3 picks one)"
python3 "$repo/yazi/themes.py" "$HOME/.config/yazi"

echo "==> Local Yazi plugins (live search for F2, hidden caches, recent projects)"
mkdir -p "$HOME/.config/yazi/plugins"
for p in live-search hide-junk recent; do
    link "$repo/yazi/plugins/$p.yazi" "$HOME/.config/yazi/plugins/$p.yazi"
done

if [ "$(uname -s)" = Linux ] && command -v ghostty >/dev/null 2>&1 && command -v zsh >/dev/null 2>&1; then
    echo "==> Yazi in the app menu (opens in Ghostty)"
    apps=${XDG_DATA_HOME:-$HOME/.local/share}/applications
    icons=${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor
    mkdir -p "$apps" "$icons/256x256/apps"
    link "$repo/linux/yazi.desktop" "$apps/yazi.desktop"
    link "$repo/linux/yazi.png" "$icons/256x256/apps/yazi.png"
    if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database "$apps"
    fi
    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        gtk-update-icon-cache -qft "$icons"
    fi
fi

echo "Done. Restart Helix (or :config-reload) and run yazi or hx."
