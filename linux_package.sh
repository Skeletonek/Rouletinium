#!/bin/bash

set -e

version=${1:-$(grep -E '^version:' pubspec.yaml | sed -E 's/version:\s*([0-9]+\.[0-9]+\.[0-9]+).*/\1/')}
if [[ -z "$version" ]]; then
  echo "Error: could not parse version from pubspec.yaml" >&2
  exit 1
fi
package_name="rouletinium"
maintainer="Łukasz Plich <l.plich@skeletonek.com>"
url="https://www.skeletonek.com/apps/rouletinium"

bundle="build/linux/x64/release/bundle"
if [[ ! -d "$bundle" ]]; then
  echo "Error: $bundle not found — run 'fvm flutter build linux --release' first" >&2
  exit 1
fi

run_fpm() {
  local target=$1 output=$2 arch=$3
  shift 3
  fpm \
    -s dir \
    -t "$target" \
    -p "build/${output}" \
    --force \
    --name "$package_name" \
    --version "$version" \
    --architecture "$arch" \
    --license "GPL-3.0" \
    --maintainer "$maintainer" \
    --url "$url" \
    "$@" \
    "$bundle"/=/usr/share/rouletinium \
    linux/rouletinium=/usr/bin/rouletinium \
    media/logo/RouletiniumLogo.png=/usr/share/pixmaps/rouletinium.png \
    linux/rouletinium.desktop=/usr/share/applications/rouletinium.desktop
}

run_fpm deb "rouletinium_${version}_amd64.deb" amd64
run_fpm rpm "rouletinium-${version}-1.x86_64.rpm" x86_64 --iteration 1
run_fpm pacman "rouletinium-${version}-1-x86_64.pkg.tar.zst" x86_64 --iteration 1

# The flatpak manifest builds from the deb package
cp "build/rouletinium_${version}_amd64.deb" build/rouletinium.deb

# Plain archive of the release bundle for distros without a matching package format
tar --numeric-owner --owner=0 --group=0 --sort=name \
  --transform "s|^\.|rouletinium-${version}|" \
  -cJf "build/rouletinium-${version}-x86_64.tar.xz" \
  -C "$bundle" .

flatpak-builder --repo build/flatpak-repo --force-clean build/flatpak-build linux/rouletinium-flatpak.yaml
flatpak build-bundle build/flatpak-repo "build/rouletinium-${version}-x86_64.flatpak" com.skeletonek.rouletinium
