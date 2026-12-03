# BhashaBridge

BhashaBridge is a Flutter MVP for worldwide 18+ language exchange. The current app is designed to run as a **local demo-first MVP** on Android, with a clear migration path to Firebase and production services.

## What works in this MVP

- **Signup/onboarding**: age 18+ gate, terms/privacy acknowledgment, native/learning language, CEFR level, interests, goal, bio/avatar, timezone.
- **Matching**: local demo matching by complementary languages, level, interests, and active hours. If no suitable partner is online, the app suggests AI practice.
- **Chat**: text chat with simulated partner replies, topic cards, role-play prompts, word game prompts, culture challenges, tap-to-translate (AI when available, offline mini-dictionary fallback), correction notes, and an equal-split speaking timer.
- **AI Tutor**: Gemini-powered tutor via backend only. Modes: conversation, grammar, translation, explanation, role-play. Includes disclosure, daily limit message, and no-personal-details warning.
- **Solo learning**: lessons, flashcards, quiz, pronunciation practice, streak, XP, badges. Data is local demo content.
- **Safety/profile**: report/block UI, safety center, privacy/terms sheets, blocked users, account deletion/reset demo, theme and language settings.

## Demo / not fully implemented yet

These are intentionally honest MVP placeholders:

- **Voice notes**: simulated in chat UI (no real audio upload/playback pipeline yet).
- **Audio/video calls**: UI stubs only (no real WebRTC media yet).
- **Group voice rooms**: not implemented yet.
- **Real moderation backend**: reports/blocks are stored locally in demo mode.
- **Real Firebase auth/database/storage**: app runs local-first without Firebase config.

Do not treat these as production-complete features.

## Launch languages

- Hindi (`hi`)
- English (`en`)

The app structure supports adding more languages by extending `lib/data/languages.dart` and ARB localization files.

## Tech

- Flutter (Material 3 UI)
- Local state: Provider + SharedPreferences
- AI backend: Node.js local server or Cloudflare Worker
- AI model: Gemini free tier, default `gemini-3.5-flash-lite`, fallback `gemini-3.1-flash-lite`
- Planned production: Firebase Spark + WebRTC (see docs)

## Quick start (Termux, on-device)

### 1. Prerequisites

- Flutter SDK installed (this workspace used Flutter 3.51 ARM64)
- Android SDK/platform-tools/build-tools installed
- Java 21
- `ANDROID_HOME`/`ANDROID_SDK_ROOT` set

Example:

```bash
export PATH=$PREFIX/bin:$PATH
export ANDROID_HOME=$PREFIX/opt/android-sdk
export ANDROID_SDK_ROOT=$PREFIX/opt/android-sdk
```

### 2. Install dependencies

```bash
cd ~/projects/bhashabridge
flutter pub get
flutter gen-l10n
```

### 3. Run backend for AI Tutor (optional but recommended)

```bash
cd ~/projects/bhashabridge/backend
cp .env.example .env
# Edit .env and set GEMINI_API_KEY=...
node server.js
```

The app defaults to `http://127.0.0.1:8787`. For Android emulator/device builds, override if needed:

```bash
flutter run --dart-define=AI_BASE_URL=http://127.0.0.1:8787
```

If you deploy the Cloudflare Worker, use its HTTPS URL instead.

### 4. Run on device

```bash
cd ~/projects/bhashabridge
flutter run
```

### 5. Build release APK (Termux-friendly)

```bash
cd ~/projects/bhashabridge
export PATH=$PREFIX/bin:$PATH
export ANDROID_HOME=$PREFIX/opt/android-sdk
export ANDROID_SDK_ROOT=$PREFIX/opt/android-sdk
flutter build apk --release --target-platform android-arm64 --no-tree-shake-icons
```

APK output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Important warnings

- **Never put Gemini API keys in the Flutter app.** Keys stay in backend env vars/secrets.
- **Free tier limits can change.** Check current Gemini limits in Google AI Studio before launch.
- **Firebase/Cloudflare/Google services may require account/payment setup for some features.** This repo avoids paid-required MVP paths where possible and documents where user setup is needed.
- **AI chats are not private like human private notes.** The app discloses that Google may use AI interactions to improve products; users should not share personal/sensitive details.

## Docs

- [docs/SETUP.md](docs/SETUP.md) - Termux/dev setup and APK build
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) - app structure and migration plan
- [docs/FIREBASE.md](docs/FIREBASE.md) - Firebase go-live checklist
- [docs/SAFETY.md](docs/SAFETY.md) - safety/privacy notes

## Project layout

```text
lib/
  app.dart
  main.dart
  core/          # theme, config, widgets, screen helpers
  data/          # models, demo data, app state, AI service
  features/      # onboarding, shell, home, match, chat, tutor, learn, profile
  l10n/          # ARB + generated localization
backend/         # Node local server + Cloudflare Worker
docs/            # setup and migration docs
```
