# Architecture

## Overview

BhashaBridge is currently a **local-first Flutter MVP**. It is intentionally runnable without Firebase so it can be built and tested on-device in Termux.

## Layers

### UI (`lib/features/`)

- `onboarding/` - signup and profile setup.
- `shell/` - bottom navigation/root shell.
- `home/` - dashboard, quick actions.
- `match/` - local matching and partner discovery.
- `chat/` - text chat, topic cards, role-play, word game, culture challenge, speaking timer, translate/correct actions.
- `tutor/` - Gemini AI tutor modes and disclosure/limits.
- `learn/` - lessons, flashcards, quiz, pronunciation, progress.
- `profile/` - settings, safety, privacy/terms, account deletion/reset.

### Core (`lib/core/`)

- `config.dart` - build-time config (`AI_BASE_URL`, optional app secret, version).
- `theme.dart` - light/dark theme, palette, gradients.
- `widgets.dart` - reusable UI primitives.
- `screen.dart` - scaffold/settings/sheet helpers.
- `l10n_ext.dart` - localization access.

### Data (`lib/data/`)

- `models.dart` - domain models.
- `languages.dart` - supported language metadata.
- `demo_data.dart` - demo partners, content, mini dictionary.
- `match_engine.dart` - local scoring/filtering.
- `ai_service.dart` - HTTP client to backend only.
- `app_state.dart` - app state, persistence, chat simulation, XP/streak/badges, AI usage tracking.

### Backend (`backend/`)

- `server.js` - local Node HTTP server.
- `worker.js` - Cloudflare Worker equivalent.
- `gemini.js` - Gemini request.
- `prompts.js` - mode prompts and guardrails.
- `store.js` - usage counters (file/KV).
- `config.js` - env config.

## Key decisions

1. **No Gemini key in app**. App calls backend; backend holds `GEMINI_API_KEY`.
2. **Demo mode first**. Real-time communication/Firebase can be added without rewriting UI.
3. **Honest MVP stubs**. Voice notes/calls/WebRTC are marked as not implemented/simulated.
4. **Localization-ready**. English/Hindi ARB files; add more ARB files for new UI languages.
5. **Free-tier safety**. Per-user daily limit + project-wide guard.

## Firebase migration path

When user provides Firebase config:

1. Add Firebase packages (`firebase_core`, `firebase_auth`, `cloud_firestore`, optionally storage/messaging).
2. Add `google-services.json` / iOS config.
3. Replace local demo repositories with Firebase implementations behind interfaces.
4. Move reports/blocks/moderation to backend-managed collections.
5. Implement real presence and matchmaking queries.
6. Add WebRTC signaling over Firestore/Realtime Database and TURN credentials from a safe backend.

## AI provider swap

`AiService` talks to a simple backend contract (`/ai/chat`, `/ai/usage`). To swap providers/models, change backend env/config or backend provider implementation; keep app contract stable.
