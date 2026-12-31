#!/bin/sh
# Installs Parayu into ~/.local/bin, then starts its setup:
#   curl -fsSL https://raw.githubusercontent.com/hunnas47/parayu/main/install.sh | sh
set -eu

main() {
    url=${PARAYU_URL:-https://github.com/hunnas47/parayu/releases/latest/download}
    file=parayu-x86_64-linux.tar.gz
    bin=$HOME/.local/bin

    [ "$(uname -s)-$(uname -m)" = Linux-x86_64 ] || fail "There is only a download for 64-bit x86 Linux. Build it from source instead."
    for c in curl tar sha256sum; do
        command -v "$c" >/dev/null || fail "$c is needed. Install it and try again."
    done

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    echo "Downloading Parayu"
    curl -fsSL -o "$tmp/$file" "$url/$file" || fail "The download failed."
    curl -fsSL -o "$tmp/$file.sha256" "$url/$file.sha256" || fail "The download failed."
    (cd "$tmp" && sha256sum -c --quiet "$file.sha256") || fail "The download is damaged. Try again."
    tar -xzf "$tmp/$file" -C "$tmp" parayu

    mkdir -p "$bin"
    # moved into place, so that a running Parayu is not disturbed
    cp "$tmp/parayu" "$bin/.parayu.new"
    chmod 755 "$bin/.parayu.new"
    mv "$bin/.parayu.new" "$bin/parayu"
    echo "Installed $bin/parayu"
    case ":$PATH:" in
        *":$bin:"*) run=parayu ;;
        *) run=$bin/parayu; echo "$bin is not in your PATH, so start it as $run" ;;
    esac

    if [ -z "${PARAYU_NO_SETUP:-}" ] && (: </dev/tty) 2>/dev/null; then
        echo
        "$bin/parayu" setup </dev/tty || { echo "To finish later: $run setup"; exit 1; }
    else
        echo "Next, choose your languages: $run setup"
    fi
}

fail() {
    echo "$1" >&2
    exit 1
}

# at the end, so that a half-downloaded script does nothing
main
