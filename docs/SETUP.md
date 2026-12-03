# Setup Guide (Termux / Android)

This guide is written for running BhashaBridge on Android with Termux.

## 1. Open the project

```bash
cd ~/projects/bhashabridge
```

## 2. Set environment

```bash
export PATH=$PREFIX/bin:$PATH
export ANDROID_HOME=$PREFIX/opt/android-sdk
export ANDROID_SDK_ROOT=$PREFIX/opt/android-sdk
```

If Flutter is installed at `$PREFIX/opt/flutter`, ensure it is on PATH.

## 3. Get Flutter packages

```bash
flutter pub get
flutter gen-l10n
```

## 4. Check code

```bash
flutter analyze
```

## 5. Start AI backend (local)

The AI Tutor needs the backend. The Gemini API key must be on the backend only.

```bash
cd ~/projects/bhashabridge/backend
cp .env.example .env
```

Edit `.env`:

```env
GEMINI_API_KEY=your_key_here
GEMINI_MODEL=gemini-3.5-flash-lite
GEMINI_FALLBACK_MODEL=gemini-3.1-flash-lite
AI_DAILY_LIMIT=10
AI_GLOBAL_DAILY_LIMIT=450
PORT=8787
```

Run:

```bash
node server.js
```

Check:

```bash
curl http://127.0.0.1:8787/health
```

## 6. Run the app

In another Termux session:

```bash
cd ~/projects/bhashabridge
export PATH=$PREFIX/bin:$PATH
export ANDROID_HOME=$PREFIX/opt/android-sdk
export ANDROID_SDK_ROOT=$PREFIX/opt/android-sdk
flutter run
```

If you use a different backend URL:

```bash
flutter run --dart-define=AI_BASE_URL=https://your-worker.example.workers.dev
```

Optional app-backend shared secret:

```bash
flutter run --dart-define=AI_BASE_URL=... --dart-define=AI_APP_SECRET=...
```

## 7. Build APK on Termux

Termux builds can be memory-constrained. This project already sets:

- `android/gradle.properties`: `-Xmx1536m`
- `android.aapt2FromMavenOverride=$PREFIX/bin/aapt2`
- `android.enableResourceOptimizations=false`
- Release `isMinifyEnabled=false`, `isShrinkResources=false`

Build:

```bash
cd ~/projects/bhashabridge
export PATH=$PREFIX/bin:$PATH
export ANDROID_HOME=$PREFIX/opt/android-sdk
export ANDROID_SDK_ROOT=$PREFIX/opt/android-sdk
flutter build apk --release --target-platform android-arm64 --no-tree-shake-icons
```

APK path:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 8. Install APK

You can install via Android file manager/package installer, or with adb if available:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

## 9. Common Termux issues

### `gradlew` not found / shebang issue

```bash
cd ~/projects/bhashabridge/android
termux-fix-shebang gradlew
chmod +x gradlew
```

### Out of memory during Gradle

- Keep `-Xmx1536m` in `android/gradle.properties`.
- Close other apps.
- Build arm64 only (`--target-platform android-arm64`).

### aapt2 errors

Ensure:

```bash
ls $PREFIX/bin/aapt2
```

and `android.aapt2FromMavenOverride` is set in `android/gradle.properties`.

### AI Tutor says offline

- Start backend: `cd backend && node server.js`
- Check `AI_BASE_URL` points to reachable server.
- Android dev uses cleartext for local `http://127.0.0.1:8787`; production should use HTTPS.

## 10. Production backend (free path)

Use Cloudflare Worker (`backend/worker.js`) for a free/no-card-friendly public HTTPS endpoint. Set secrets in Cloudflare, not in the app. See README and Firebase docs.
