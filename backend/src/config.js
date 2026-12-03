// Central configuration for the AI backend.
// Change the model or provider here (or with env vars) — never in the app.

const env = globalThis.process?.env ?? {};

export const config = {
  // The Gemini API key lives ONLY on the server. The phone never sees it.
  geminiApiKey: env.GEMINI_API_KEY ?? '',

  // Gemini model. Free tier as of Dec 2026:
  //   gemini-3.5-flash-lite  -> ~500 requests/day free (recommended for MVP)
  //   gemini-3.8-flash       -> ~20 requests/day free (too low for many users)
  // Verify your own limits in Google AI Studio. Swap this single value to change models.
  model: env.GEMINI_MODEL ?? 'gemini-3.5-flash-lite',
  fallbackModel: env.GEMINI_MODEL_FALLBACK ?? 'gemini-3.1-flash-lite',

  apiBase: env.GEMINI_API_BASE ?? 'https://generativelanguage.googleapis.com/v1beta',

  // Per-user daily limit (applies to every AI request).
  dailyLimitPerUser: Number(env.AI_DAILY_LIMIT ?? 10),

  // Project-wide guard so one busy day cannot burn the whole free quota.
  // Gemini Flash-Lite free tier is roughly 500 requests/day for the whole project.
  globalDailyLimit: Number(env.AI_GLOBAL_DAILY_LIMIT ?? 450),

  // Optional shared secret the app sends. Stops random internet users from
  // hammering your endpoint. Set the same value in the app with
  // --dart-define=AI_APP_SECRET=...
  appSecret: env.AI_APP_SECRET ?? '',

  // Prompt version lets you invalidate cached/old behaviour later.
  promptVersion: '2026-12-01',
};

export const TUTOR_MODES = [
  'conversation',
  'grammar',
  'translate',
  'explain',
  'roleplay',
];
