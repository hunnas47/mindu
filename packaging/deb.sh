#!/bin/sh
# usage: deb.sh <mindu binary> <output.deb>
set -eu
here=$(dirname "$(realpath "$0")")/..
version=$(sed -n 's/^version = "\(.*\)"/\1/p' "$here/Cargo.toml" | head -1)
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
chmod 755 "$root"
doc=$root/usr/share/doc/mindu
install -Dm755 "$1" "$root/usr/bin/mindu"
install -Dm644 "$here/NOTICE" "$doc/copyright"
printf '\nMindu is licensed under the Apache License 2.0; see /usr/share/common-licenses/Apache-2.0.\n' >> "$doc/copyright"
install -Dm644 "$here/README.md" "$doc/README.md"
mkdir -p "$root/DEBIAN"
cat > "$root/DEBIAN/control" <<END
Package: mindu
Version: $version
Architecture: amd64
Maintainer: hunnas47 <74640115+hunnas47@users.noreply.github.com>
Installed-Size: $(du -sk "$root/usr" | cut -f1)
Depends: libc6 (>= 2.34), pulseaudio-utils, xdotool, libnotify-bin, curl, gzip, procps
Section: utils
Priority: optional
Homepage: https://github.com/hunnas47/mindu
Description: offline voice typing in Malayalam, English and more
 Press a key, talk, and the words appear in whatever window you are in, while
 you are still talking. Speech is recognized on this computer; the internet is
 only used to download languages. Needs an X11 session.
 .
 Run "mindu setup" once after installing.
END
dpkg-deb --root-owner-group --build "$root" "$2"
