# Tide · Firebase Integration Guide

## What's in this folder

| File | What it does |
|------|-------------|
| `lib/main.dart` | Firebase init before `runApp` |
| `lib/models/task.dart` | Task model + `fromDoc` / `toMap` converters |
| `lib/services/auth_service.dart` | Sign up / in / out |
| `lib/services/task_repository.dart` | Firestore CRUD + real-time stream (**fixed**) |
| `lib/services/storage_service.dart` | Avatar upload |
| `lib/screens/auth_gate.dart` | Routes login ↔ home via `authStateChanges` |
| `lib/screens/login_screen.dart` | Email + password UI |
| `lib/screens/home_screen.dart` | Live task list via `StreamBuilder` (**fixed**) |
| `lib/widgets/task_card.dart` | Row widget — accepts `task` + `onToggle` |
| `lib/widgets/add_task_sheet.dart` | Bottom sheet — accepts `onSave(title, priority)` |
| `firestore.rules` | Locks tasks to their owner |
| `storage.rules` | Locks avatars to their owner |
| `firebase.json` | Hosting + rules config |
| `firestore.indexes.json` | Required empty indexes file |
| `deploy.sh` | One-shot setup + deploy script |

---

## Fixes applied vs. the Notion doc

| # | Issue | Fix |
|---|-------|-----|
| 1 | `signOut` was fire-and-forget | Wrapped in `_signOut()` — awaited, try/catch, mounted guard |
| 2 | `addTask` duplicated field names from `toMap()` | Now calls `Task(...).toMap()` — one source of truth |
| 3 | `TaskCard` / `AddTaskSheet` only described, not provided | Both widgets written and wired to the correct callbacks |

---

## Step-by-step integration

### 1 · Copy files into your project

Drop every file in `lib/` into the matching path in your Flutter project.
Copy `firestore.rules`, `storage.rules`, `firebase.json`, and
`firestore.indexes.json` into your **project root**.

### 2 · Firebase Console (one-time)

1. `console.firebase.google.com` → **Add project** → name: `tide-zero2dev`
2. **Build → Firestore** → Create database → test mode → `asia-south1`
3. **Build → Authentication → Email/Password → Enable**
4. **Build → Storage → Get started** (test mode)

### 3 · Connect Firebase to Flutter

Run in your project folder:

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
flutterfire configure   # pick tide-zero2dev
flutter pub add firebase_core cloud_firestore firebase_auth firebase_storage
```

`flutterfire configure` writes `lib/firebase_options.dart` — do not edit it.

### 4 · Run or deploy

```bash
# Local test
flutter run

# Ship to the web
flutter build web
firebase deploy --only hosting
firebase deploy --only firestore:rules,storage
```

Or run `./deploy.sh` (does all of the above in one shot).

---

## pubspec.yaml dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.6
  firebase_core: ^3.6.0
  cloud_firestore: ^5.4.4
  firebase_auth: ^5.3.1
  firebase_storage: ^12.3.4
```

---

## Gotchas

- **Dart 3 required.** `login_screen.dart` uses the switch-expression syntax
  introduced in Dart 3 (Flutter ≥ 3.10). Run `flutter --version` to confirm.
- **`firebase_options.dart` is not included** — it's generated for your
  specific project by `flutterfire configure`. Never commit API keys by hand.
- **First Firestore query** on production may throw "query requires an index".
  The error message in the debug console contains a one-click link to create it.
- **Deploy rules before launch.** Firestore and Storage ship in test mode
  (open to the internet). Run `firebase deploy --only firestore:rules,storage`
  before going live.
