#!/bin/bash

# Copies the release APK produced by 'fvm flutter build apk --release'
# into build/ with a versioned name.

set -e

version=${1:-$(grep -E '^version:' pubspec.yaml | sed -E 's/version:\s*([0-9]+\.[0-9]+\.[0-9]+).*/\1/')}
if [[ -z "$version" ]]; then
  echo "Error: could not parse version from pubspec.yaml" >&2
  exit 1
fi

apk="build/app/outputs/flutter-apk/app-release.apk"
if [[ ! -f "$apk" ]]; then
  echo "Error: $apk not found — run 'fvm flutter build apk --release' first" >&2
  exit 1
fi

cp "$apk" "build/Rouletinium-${version}-Android.apk"
echo "Created build/Rouletinium-${version}-Android.apk"
