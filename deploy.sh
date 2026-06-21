#!/bin/bash
# Tide — Firebase setup + deploy
# Run this once from your Flutter project root after copying all lib/ files.
set -e

echo ""
echo "=============================="
echo "  Tide · Firebase Deploy"
echo "=============================="
echo ""

# ── 1. Check Flutter ──────────────────────────────────────────────────────────
if ! command -v flutter &>/dev/null; then
  echo "❌  Flutter not found. Install from https://flutter.dev"
  exit 1
fi
echo "✅  Flutter: $(flutter --version | head -1)"

# ── 2. Install Firebase CLI if missing ────────────────────────────────────────
if ! command -v firebase &>/dev/null; then
  echo "📦  Installing Firebase CLI..."
  npm install -g firebase-tools
fi
echo "✅  Firebase CLI: $(firebase --version)"

# ── 3. Install FlutterFire CLI if missing ─────────────────────────────────────
if ! dart pub global list 2>/dev/null | grep -q flutterfire_cli; then
  echo "📦  Installing FlutterFire CLI..."
  dart pub global activate flutterfire_cli
fi
echo "✅  FlutterFire CLI ready"

# ── 4. Log in ─────────────────────────────────────────────────────────────────
echo ""
echo "🔐  Logging into Firebase (opens browser)..."
firebase login

# ── 5. Wire Firebase to this Flutter project ──────────────────────────────────
echo ""
echo "🔧  Configuring Firebase for this project..."
echo "    → Pick 'tide-zero2dev' when prompted."
echo "    → Select your platforms (Android / iOS / web)."
flutterfire configure

# ── 6. Add Flutter packages ───────────────────────────────────────────────────
echo ""
echo "📦  Adding Firebase Flutter packages..."
flutter pub add firebase_core cloud_firestore firebase_auth firebase_storage

# ── 7. Build web ──────────────────────────────────────────────────────────────
echo ""
echo "🏗️   Building web app..."
flutter build web

# ── 8. Deploy ─────────────────────────────────────────────────────────────────
echo ""
echo "🚀  Deploying hosting + rules..."
firebase deploy --only hosting
firebase deploy --only firestore:rules,storage

echo ""
echo "=============================="
echo "✅  Done!"
echo "🌊  Live at: https://tide-zero2dev.web.app"
echo "=============================="
