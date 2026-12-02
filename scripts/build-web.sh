#!/usr/bin/env bash
set -euo pipefail
export CI=true
export FLUTTER_SUPPRESS_ANALYTICS=true
SDK_VERSION=3.35.5
SDK_DIR="/tmp/p04-flutter-${SDK_VERSION}"
if [ ! -x "$SDK_DIR/flutter/bin/flutter" ]; then
  mkdir -p "$SDK_DIR"
  curl --fail --location --retry 2 --connect-timeout 30 "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${SDK_VERSION}-stable.tar.xz" -o "$SDK_DIR/flutter.tar.xz"
  tar -xJf "$SDK_DIR/flutter.tar.xz" -C "$SDK_DIR"
  rm "$SDK_DIR/flutter.tar.xz"
fi
export PATH="$SDK_DIR/flutter/bin:$PATH"
git config --global --add safe.directory "$SDK_DIR/flutter"
flutter --version
flutter pub get
flutter build web --release --no-web-resources-cdn
test -s build/web/index.html
test -s build/web/main.dart.js
echo "P04: Flutter Web build complete"
