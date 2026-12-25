#!/bin/sh
# Install Helix's debuggers and, on Linux, its language servers and linters
# (macOS gets those from Homebrew in install.sh). No root: everything goes to
# ~/.local. Downloads are pinned and checked; what is already there is skipped,
# so this is safe to run again.
set -eu

bin=$HOME/.local/bin
share=$HOME/.local/share/hx-tools
mkdir -p "$bin" "$share"
missing=

os=$(uname -s)
case "$(uname -m)" in
x86_64 | amd64) arch=x64 ;;
aarch64 | arm64) arch=arm64 ;;
*)
    echo "Unsupported processor: $(uname -m)" >&2
    exit 1
    ;;
esac

have() { command -v "$1" >/dev/null 2>&1; }

# fetch <url> <sha256> <file>
fetch() {
    curl -fsSL --retry 2 -o "$3" "$1"
    if ! echo "$2  $3" | shasum -a 256 -c - >/dev/null 2>&1; then
        rm -f "$3"
        echo "Checksum mismatch: $1" >&2
        exit 1
    fi
}

# launcher <name> <program>: a script, not a link, so that the program finds
# the files beside it.
launcher() {
    printf '#!/bin/sh\nexec "%s" "$@"\n' "$2" >"$bin/$1"
    chmod +x "$bin/$1"
}

# install_with <command it provides> <installer> <args...>
install_with() {
    have "$1" && return 0
    want=$1
    shift
    if have "$1"; then
        echo "==> $want"
        "$@"
    else
        missing="$missing $want(needs $1)"
    fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# --- Python: debugpy. It gets a session of its own (setsid): otherwise it
# takes the terminal's keyboard for the debugged program and Helix freezes.
debugpy=1.8.23
python=$share/debugpy-$debugpy/bin/python
if ! "$python" -c 'import debugpy' 2>/dev/null; then
    echo "==> debugpy $debugpy"
    python3 -m venv "$share/debugpy-$debugpy"
    "$python" -m pip install --quiet --disable-pip-version-check "debugpy==$debugpy"
fi
cat >"$bin/hx-debugpy" <<EOF
#!/bin/sh
exec "$python" -c 'import os, runpy; os.setsid(); runpy.run_module("debugpy.adapter", run_name="__main__")'
EOF
chmod +x "$bin/hx-debugpy"

# --- Linux: what Homebrew installs on macOS
if [ "$os" = Linux ]; then
    # Delve 1.25 debugs programs built with Go 1.22 to 1.25.
    install_with dlv go install github.com/go-delve/delve/cmd/dlv@v1.25.2
    install_with docker-compose-langserver bun add --global @microsoft/compose-language-service@1.0.0

    if ! have shellcheck; then
        echo "==> shellcheck"
        case $arch in
        x64) a=x86_64 sum=11b3672390576d2dc9d7172d52d51a90f917100b07e0f840a1a96bcc6bc9294e ;;
        arm64) a=aarch64 sum=67c620344c90f87fe229844d537bc45499c9e6bb93efeb136d0ccf05b6f51aed ;;
        esac
        fetch "https://github.com/koalaman/shellcheck/releases/download/v0.12.0/shellcheck-v0.12.0.linux.$a.tar.gz" \
            "$sum" "$tmp/shellcheck.tgz"
        tar xzf "$tmp/shellcheck.tgz" -C "$tmp"
        install -m755 "$tmp/shellcheck-v0.12.0/shellcheck" "$bin/shellcheck"
    fi
    if ! have shfmt; then
        echo "==> shfmt"
        case $arch in
        x64) a=amd64 sum=f2492d84c0608cccadabf7b1f94f0b669352f17c5d19ecac5f1418b6835f5e41 ;;
        arm64) a=arm64 sum=80d76b688845a088c186a33842ab92678de473535e8c4a52a8777d0c69bd435a ;;
        esac
        fetch "https://github.com/mvdan/sh/releases/download/v3.15.0/shfmt_v3.15.0_linux_$a" "$sum" "$tmp/shfmt"
        install -m755 "$tmp/shfmt" "$bin/shfmt"
    fi
    if ! have taplo; then
        echo "==> taplo (TOML)"
        case $arch in
        x64) a=x86_64 sum=8fe196b894ccf9072f98d4e1013a180306e17d244830b03986ee5e8eabeb6156 ;;
        arm64) a=aarch64 sum=033681d01eec8376c3fd38fa3703c79316f5e14bb013d859943b60a07bccdcc3 ;;
        esac
        fetch "https://github.com/tamasfe/taplo/releases/download/0.10.0/taplo-linux-$a.gz" "$sum" "$tmp/taplo.gz"
        gunzip "$tmp/taplo.gz"
        install -m755 "$tmp/taplo" "$bin/taplo"
    fi
    if ! have lua-language-server; then
        echo "==> lua-language-server"
        case $arch in
        x64) sum=a43117ea088ff99c5b312e57c2d491d5fe4d31c9014550778d95aee1e356a558 ;;
        arm64) sum=daf2d6378fb77f33276918503e2bef365c68f5b53961e0a6a66ae22657340e6d ;;
        esac
        fetch "https://github.com/LuaLS/lua-language-server/releases/download/3.19.4/lua-language-server-3.19.4-linux-$arch.tar.gz" \
            "$sum" "$tmp/lua.tgz"
        rm -rf "$share/lua-language-server"
        mkdir "$share/lua-language-server"
        tar xzf "$tmp/lua.tgz" -C "$share/lua-language-server"
        launcher lua-language-server "$share/lua-language-server/bin/lua-language-server"
    fi
fi

if [ -n "$missing" ]; then
    echo "Skipped:$missing"
fi
