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

# --- Rust, C and C++: CodeLLDB
codelldb=1.12.3
if [ ! -x "$share/codelldb-$codelldb/adapter/codelldb" ]; then
    echo "==> CodeLLDB $codelldb"
    case "$os-$arch" in
    Linux-x64) sum=1cd7f386598022b51a5b93b9ffa23e812b23f519cfe1833384ec4bef4bfd1be1 ;;
    Linux-arm64) sum=0887f67d440554617894266f80706b700907c36b95e6e49d23b95a0e05318101 ;;
    Darwin-x64) sum=e25cc716b94c62c07fec268ff2785d2b797245b160502baef8b9c970a0c4d8e8 ;;
    Darwin-arm64) sum=2f114a990e1b368dd1dbd33c80c0e719767af2d228391ec0df0571c957f9ac91 ;;
    esac
    platform=$(echo "$os" | tr '[:upper:]' '[:lower:]')-$arch
    fetch "https://github.com/vadimcn/codelldb/releases/download/v$codelldb/codelldb-$platform.vsix" \
        "$sum" "$tmp/codelldb.zip"
    unzip -q "$tmp/codelldb.zip" 'extension/adapter/*' 'extension/lldb/*' 'extension/lang_support/*' -d "$tmp"
    mv "$tmp/extension" "$share/codelldb-$codelldb"
fi
launcher hx-codelldb "$share/codelldb-$codelldb/adapter/codelldb"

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
    install_with golangci-lint-langserver go install github.com/nametake/golangci-lint-langserver@v0.0.12
    install_with shellcheck pipx install shellcheck-py==0.12.0.1
    install_with shfmt pipx install shfmt-py==4.3.0
    install_with docker-langserver bun add --global dockerfile-language-server-nodejs@0.15.0
    install_with docker-compose-langserver bun add --global @microsoft/compose-language-service@1.0.0

    if ! have golangci-lint; then
        echo "==> golangci-lint"
        case $arch in
        x64) a=amd64 sum=9bb2f6f4a1d527a30f4dbf185efcb6435e86578f3bef62eb0a476467ca15e758 ;;
        arm64) a=arm64 sum=528fd13315d32c624407cbd1f8e0193cbb469c3911ff5c998fbc5a40091e1066 ;;
        esac
        fetch "https://github.com/golangci/golangci-lint/releases/download/v2.16.0/golangci-lint-2.16.0-linux-$a.tar.gz" \
            "$sum" "$tmp/golangci.tgz"
        tar xzf "$tmp/golangci.tgz" -C "$tmp"
        install -m755 "$tmp/golangci-lint-2.16.0-linux-$a/golangci-lint" "$bin/golangci-lint"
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
    if ! have typos-lsp; then
        echo "==> typos-lsp (spell checker)"
        case $arch in
        x64) a=x86_64 sum=cdd113975772a51362b9a56a162c532ee75b73700bcb3c1205618ed9a4726d27 ;;
        arm64) a=aarch64 sum=494871f9d95e146ebf1ad2ccdd5f0149729c68f2124d548f25f1d225b5b56e05 ;;
        esac
        fetch "https://github.com/tekumara/typos-lsp/releases/download/v0.1.59/typos-lsp-v0.1.59-$a-unknown-linux-gnu.tar.gz" \
            "$sum" "$tmp/typos.tgz"
        tar xzf "$tmp/typos.tgz" -C "$tmp" typos-lsp
        install -m755 "$tmp/typos-lsp" "$bin/typos-lsp"
    fi
    if ! have marksman; then
        echo "==> marksman (Markdown)"
        case $arch in
        x64) sum=17fefa47545f798cea8b92fe28a4a1e12c9bde016035c0f040a9cca363ca2f84 ;;
        arm64) sum=63ee15f8e766cdc1dc9546a15755077af7adf02b46777eb3b579e9ad1b79e7d0 ;;
        esac
        fetch "https://github.com/artempyanykh/marksman/releases/download/2026-12-18/marksman-linux-$arch" \
            "$sum" "$tmp/marksman"
        install -m755 "$tmp/marksman" "$bin/marksman"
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
