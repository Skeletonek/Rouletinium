#!/bin/bash

# Adds external download links for the release artifacts to a GitLab release.
# The files themselves are hosted at www.skeletonek.com (uploaded separately);
# this script only registers the links. Run the platform packaging scripts
# first so the local artifact names can be verified against build/.

set -e

version=${1:-$(grep -E '^version:' pubspec.yaml | sed -E 's/version:\s*([0-9]+\.[0-9]+\.[0-9]+).*/\1/')}
if [[ -z "$version" ]]; then
  echo "Error: could not parse version from pubspec.yaml" >&2
  exit 1
fi

base_url="https://www.skeletonek.com/filen/apps/rouletinium"
artifacts=(
  "Windows/Rouletinium-${version}-Win_x64.exe"
  "Windows/Rouletinium-${version}-Win_x64.zip"
  "Linux/rouletinium-${version}-x86_64.flatpak"
  "Linux/rouletinium-${version}-1-x86_64.pkg.tar.zst"
  "Linux/rouletinium-${version}-1.x86_64.rpm"
  "Linux/rouletinium_${version}_amd64.deb"
  "Linux/rouletinium-${version}-x86_64.tar.xz"
  "Android/Rouletinium-${version}-Android.apk"
)

# Links are added regardless; missing local files are only a warning so a
# release can be prepared before every platform has been built.
for rel in "${artifacts[@]}"; do
  name=${rel##*/}
  if [[ ! -f "build/$name" ]]; then
    echo "Warning: build/$name not found locally" >&2
  fi
done

json="["
sep=""
for rel in "${artifacts[@]}"; do
  name=${rel##*/}
  json+="${sep}{\"name\":\"${name}\",\"url\":\"${base_url}/${rel}\"}"
  sep=","
done
json+="]"

glab release upload "$version" --assets-links="$json"
echo "Added ${#artifacts[@]} asset links to release ${version}"
