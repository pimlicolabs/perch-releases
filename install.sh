#!/bin/sh
# Install perch, the command that sets up a dev machine for your agents:
#
#   curl -fsSL https://raw.githubusercontent.com/pimlicolabs/perch-releases/main/install.sh | sh
#
# It downloads the latest release for this machine (macOS or Linux, amd64 or
# arm64), checks it against the release's SHA256SUMS and installs it as
# /usr/local/bin/perch, with sudo if that directory is not writable.
#
#   PERCH_VERSION=v0.1.0          a given release instead of the latest
#   PERCH_INSTALL_DIR=~/.local/bin  another directory
set -eu

repo=pimlicolabs/perch-releases
version=${PERCH_VERSION:-latest}
dir=${PERCH_INSTALL_DIR:-/usr/local/bin}

fail() {
  echo "perch: $*" >&2
  exit 1
}

case $(uname -s) in
Darwin) os=darwin ;;
Linux) os=linux ;;
*) fail "no build for $(uname -s); there are builds for macOS and Linux" ;;
esac
case $(uname -m) in
x86_64 | amd64) arch=amd64 ;;
arm64 | aarch64) arch=arm64 ;;
*) fail "no build for $(uname -m); there are builds for amd64 and arm64" ;;
esac
file=perch-$os-$arch

if [ "$version" = latest ]; then
  url=https://github.com/$repo/releases/latest/download
else
  url=https://github.com/$repo/releases/download/$version
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

echo "Downloading $file ($version)"
curl -fsSL -o "$tmp/$file" "$url/$file" || fail "could not download $url/$file"
curl -fsSL -o "$tmp/SHA256SUMS" "$url/SHA256SUMS" || fail "could not download $url/SHA256SUMS"

want=$(awk -v f="$file" '$2 == f { print $1 }' "$tmp/SHA256SUMS")
if command -v sha256sum >/dev/null 2>&1; then
  got=$(sha256sum "$tmp/$file" | awk '{ print $1 }')
else
  got=$(shasum -a 256 "$tmp/$file" | awk '{ print $1 }')
fi
[ -n "$want" ] && [ "$got" = "$want" ] || fail "$file does not match SHA256SUMS; not installing it"

sudo=
if ! { [ -d "$dir" ] && [ -w "$dir" ]; } && ! { [ ! -e "$dir" ] && mkdir -p "$dir" 2>/dev/null; }; then
  command -v sudo >/dev/null 2>&1 ||
    fail "$dir is not writable and there is no sudo; set PERCH_INSTALL_DIR to a directory you can write"
  echo "Installing to $dir needs sudo"
  sudo=sudo
fi
$sudo mkdir -p "$dir"
$sudo install -m 755 "$tmp/$file" "$dir/perch"

echo "Installed $("$dir/perch" --version) as $dir/perch"
case ":$PATH:" in
*":$dir:"*) ;;
*) echo "$dir is not on your PATH: add it, or run $dir/perch" ;;
esac
echo
echo "Next: perch up user@your-server"
