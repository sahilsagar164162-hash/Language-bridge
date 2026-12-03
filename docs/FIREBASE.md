# Firebase Go-Live Checklist

This app currently runs in **local demo mode**. Use this checklist when you are ready to connect real Firebase services.

## Before you start

- Firebase/Google setup may require account verification and some services may have billing requirements depending on usage/features. **Do not add a card or enable paid plans unless you decide to.**
- Keep the MVP on Spark/free options where possible.
- Gemini API key must remain on backend, never in Flutter app.

## 1. Create Firebase project

1. Go to Firebase console and create project `BhashaBridge`.
2. Add Android app with package name: `app.bhasha.bhashabridge`.
3. Download `google-services.json`.
4. Place it at `android/app/google-services.json`.

## 2. Add FlutterFire/Firebase packages

Add packages carefully and test on-device build:

```yaml
dependencies:
  firebase_core: ...
  firebase_auth: ...
  cloud_firestore: ...
  firebase_storage: ...      # optional
  firebase_messaging: ...    # optional
```

Also configure Gradle plugins as required by the chosen FlutterFire versions.

## 3. Authentication

- Enable Email/Password or preferred auth provider.
- Create real account records in Firestore after signup.
- Enforce age 18+ in onboarding and backend rules where possible.

## 4. Firestore data model (suggested)

- `users/{uid}`: profile, languages, level, interests, goal, timezone, xp, streak, badges.
- `matches/{id}`: participants, score, status.
- `threads/{id}`: participants, lastMessage, createdAt.
- `threads/{id}/messages/{msgId}`: text, sender, createdAt, kind, translation, correction.
- `reports/{id}`: reporter, target, reason, details, createdAt.
- `blocks/{uid}/blocked/{targetUid}`: block record.

## 5. Security rules

- Users can read/write only their own profile.
- Thread/message access only for participants.
- Reports writable by authenticated users; readable by admins/moderation backend.
- Block lists private to owner.
- Validate message size/type.

A starter `firestore.rules` file should be added and tightened before production.

## 6. Storage (optional)

If adding real voice notes/images:

- Use Firebase Storage.
- Add size/type limits.
- Store metadata in Firestore.
- Add moderation/deletion policy.

## 7. AI backend

Do **not** use Firebase Spark Cloud Functions for Gemini outbound calls unless your plan supports required outbound networking. Use:

- Local Node backend for dev.
- Cloudflare Worker for free HTTPS deployment.

Set secrets in backend environment, not app.

## 8. WebRTC calls

For real calls later:

- Add `flutter_webrtc`.
- Implement signaling (Firestore/RTDB).
- Configure STUN/TURN. TURN servers may have cost; warn before enabling paid providers.
- Add explicit call accept/decline and no-recording consent UX.

## 9. Privacy/compliance

- Publish real Privacy Policy and Terms URLs.
- Add account deletion flow that deletes backend data.
- Add moderation/contact process.
- Review Google Play user data, AI, and reporting requirements before release.
