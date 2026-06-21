#!/usr/bin/env bash
# Bootstraps the Flutter SDK inside the Codespace / dev container.
#
# This repo intentionally ships lib/ + Firebase config only (no
# android/ios/web folders, no pubspec.lock) — see README.md. This script
# installs Flutter and backfills the native platform projects on first run.
# `flutter create .` never overwrites existing files, so it's safe to re-run.
set -euo pipefail

FLUTTER_HOME="$HOME/flutter"

if [ ! -d "$FLUTTER_HOME" ]; then
  echo "==> Cloning Flutter SDK (stable channel)..."
  git clone https://github.com/flutter/flutter.git -b stable "$FLUTTER_HOME" --depth 1
fi

export PATH="$FLUTTER_HOME/bin:$FLUTTER_HOME/bin/cache/dart-sdk/bin:$PATH"
if ! grep -q 'flutter/bin' "$HOME/.bashrc" 2>/dev/null; then
  echo 'export PATH="$HOME/flutter/bin:$PATH"' >>"$HOME/.bashrc"
fi

echo "==> Configuring Flutter..."
flutter config --no-analytics --enable-web

echo "==> Precaching Flutter web artifacts..."
flutter precache --web

if [ ! -d "android" ] || [ ! -d "web" ]; then
  echo "==> Backfilling native platform folders (android, web)..."
  flutter create . --platforms=android,web --org com.example >/dev/null
fi

echo "==> Fetching packages..."
flutter pub get

flutter doctor -v

cat <<'EOF'

Tide is ready.

  Run on the web:
    flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
    then open the forwarded "Flutter Web" port from the Ports tab.

  Real Firebase config (replaces the placeholder lib/firebase_options.dart):
    npm install -g firebase-tools
    dart pub global activate flutterfire_cli
    firebase login
    flutterfire configure

  Note: Codespaces has no Android emulator (no KVM access), so
  `flutter build apk` works but `flutter run` on a virtual device does not.
  Use Flutter Web for interactive development here, and a local machine /
  physical device for Android or iOS testing.

EOF
