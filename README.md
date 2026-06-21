# Tide

Tide is a task-management app built with **Flutter** on **your Firebase
backend** (Auth + Firestore + Storage + rules), with a **Gemini-powered Gen
AI** layer wired on top via **Firebase AI Logic** — so the API key never
lives in the app and there's no server to run. App Check is the secure
bridge.

[![Flutter CI](https://github.com/OWNER/REPO/actions/workflows/ci.yml/badge.svg)](https://github.com/OWNER/REPO/actions/workflows/ci.yml)
[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/OWNER/REPO)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> Replace `OWNER/REPO` above with your GitHub username/repo once it's pushed.

---

## Quick start

This repo ships `lib/` + Firebase config only (no `android/`, `ios/`, `web/`
folders, no `pubspec.lock`) — `flutter create .` backfills those natively
generated platform folders without ever touching `lib/` or `pubspec.yaml`.
CI and the Codespaces setup script both do this automatically.

### Option A — GitHub Codespaces (zero local setup)

1. **Code → Codespaces → Create codespace on main** (or click the badge above).
2. Wait for the container to finish bootstrapping (~2–3 min the first time —
   it clones the Flutter SDK and runs `flutter create .`).
3. Run the app on the web:
   ```bash
   flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080
   ```
   then open the forwarded **Flutter Web** port from the **Ports** tab.

   Codespaces has no Android emulator (no KVM access), so use Flutter Web for
   interactive development there; build APKs in CI or test on Android/iOS
   from a local machine or physical device.

### Option B — Local machine

```bash
git clone https://github.com/OWNER/REPO.git
cd tide
flutter create . --platforms=android,ios,web   # backfills native platform folders
flutter pub get
flutterfire configure                           # writes your real lib/firebase_options.dart
flutter run
```

In the Firebase console (project `tide-zero2dev`), make sure these are on:
**Authentication → Email/Password**, **Firestore**, **Storage**, and
**App Check** (Gemini Developer API / AI Logic enabled, debug provider for
dev). See `SETUP.md` for the full backend walkthrough.

`firebase_options.dart` ships here as a **placeholder** so the project
compiles; `flutterfire configure` replaces it with your real values — never
hand-edit or commit real keys.

---

## Continuous integration

Every push and pull request to `main` runs [`.github/workflows/ci.yml`](.github/workflows/ci.yml):

| Job | What it does |
|---|---|
| **Analyze & test** | `flutter analyze` + `flutter test` (required check) |
| **Build (Web)** | Backfills `web/`, runs `flutter build web --release`, uploads the build as an artifact |
| **Build (Android debug APK)** | Backfills `android/`, runs `flutter build apk --debug`, uploads the APK as an artifact |

The Android/Web builds use the placeholder Firebase config, so they're
compile checks, not release artifacts — run `flutterfire configure` locally
before shipping a real build.

---

## What's inside

| File | Purpose |
|------|---------|
| `lib/services/ai_service.dart` | The Gemini bridge — summarize, classify, extract, generate, converse + the capstone. |
| `lib/services/task_repository.dart` | Firestore CRUD + `snapshotTasks()` (grounding) and `updatePriority()` (auto-tag). |
| `lib/services/auth_service.dart` | Sign up / in / out. |
| `lib/services/storage_service.dart` | Avatar upload. |
| `lib/models/task.dart` | Task model + Firestore converters. |
| `lib/screens/` | Auth gate, login, home, plan-my-day, daily assistant, AI chat. |
| `lib/widgets/` | Task card, add-task sheet (with "Smart fill"), chat bubble. |
| `lib/main.dart` | Firebase + App Check init. |
| `firestore.rules` / `storage.rules` | Lock data to its owner. |
| `firebase.json`, `firestore.indexes.json`, `deploy.sh` | Hosting + deploy config. |
| `test/` | Unit tests (Task model). |
| `.github/workflows/ci.yml` | Analyze, test, and build in the cloud. |
| `.devcontainer/` | GitHub Codespaces configuration. |

### The five patterns + capstone

| Pattern | In the app |
|---|---|
| **Summarize** | Daily assistant → "Summarize my day" |
| **Classify** | The wand on each task auto-tags its priority → saved via `updatePriority` |
| **Extract** | "Smart fill" in the add-task sheet → `addTask` |
| **Generate** | Daily assistant nudge, `rewrite`, and "Plan my day" |
| **Converse** | Chat with Gemini (streamed) |
| **Capstone — Plan my day** | Reads your real Firestore tasks, asks Gemini to order them. AI suggests; it never edits your data. |

Grounding, safe JSON parsing (`try`/`catch` + tolerant decode), graceful
fallbacks, low temperature for data vs. higher for writing, and capped output
tokens are all applied per standard reliability/cost guidance.

---

## License

MIT — see [LICENSE](LICENSE).
