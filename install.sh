#!/bin/sh
# Installs Mindu into ~/.local/bin, then starts its setup:
#   curl -fsSL https://raw.githubusercontent.com/hunnas47/mindu/main/install.sh | sh
set -eu

main() {
    url=${MINDU_URL:-https://github.com/hunnas47/mindu/releases/latest/download}
    file=mindu-x86_64-linux.tar.gz
    bin=$HOME/.local/bin

    [ "$(uname -s)-$(uname -m)" = Linux-x86_64 ] || fail "There is only a download for 64-bit x86 Linux. Build it from source instead."
    for c in curl tar sha256sum; do
        command -v "$c" >/dev/null || fail "$c is needed. Install it and try again."
    done

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    trap 'exit 1' INT TERM
    echo "Downloading Mindu"
    get --progress-bar "$file"
    get -s "$file.sha256"
    (cd "$tmp" && sha256sum -c --quiet "$file.sha256") || fail "The download is damaged. Try again."
    tar -xzf "$tmp/$file" -C "$tmp" mindu

    mkdir -p "$bin"
    # moved into place, so that a running Mindu is not disturbed
    cp "$tmp/mindu" "$bin/.mindu.new"
    chmod 755 "$bin/.mindu.new"
    mv "$bin/.mindu.new" "$bin/mindu"
    echo "Installed $bin/mindu"
    case ":$PATH:" in
        *":$bin:"*) run=mindu ;;
        *) run=$bin/mindu; echo "$bin is not in your PATH, so start it as $run" ;;
    esac

    if [ -z "${MINDU_NO_SETUP:-}" ] && (: </dev/tty) 2>/dev/null; then
        echo
        "$bin/mindu" setup </dev/tty || { echo "To finish later: $run setup"; exit 1; }
    else
        echo "Next, choose your languages: $run setup"
    fi
}

# get <curl option> <file>: moves on from servers that don't answer, and tries stalled downloads again
get() {
    curl -fL "$1" --connect-timeout 8 --speed-limit 1000 --speed-time 15 --retry 4 --retry-connrefused \
        -o "$tmp/$2" "$url/$2" || fail "The download failed. Try again in a while."
}

fail() {
    echo "$1" >&2
    exit 1
}

# at the end, so that a half-downloaded script does nothing
main
