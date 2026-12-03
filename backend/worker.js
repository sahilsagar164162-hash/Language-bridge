// Cloudflare Worker version of the backend (free plan: 100k requests/day, no card).
// Same prompts and model as server.js; usage counters live in Workers KV.
//
// Deploy:  npm i -g wrangler   (or npx wrangler)
//          wrangler kv namespace create AI_KV
//          wrangler secret put GEMINI_API_KEY
//          wrangler deploy
import { config } from './src/config.js';
import { tutorReply, AiError } from './src/gemini.js';

const CORS = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': 'content-type,x-user-id,x-app-secret',
  'access-control-allow-methods': 'GET,POST,OPTIONS',
};

const json = (status, data) =>
  new Response(JSON.stringify(data), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8', ...CORS },
  });

const pacificDay = () =>
  new Intl.DateTimeFormat('en-CA', {
    timeZone: 'America/Los_Angeles',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(new Date());

async function bump(kv, key) {
  const n = Number((await kv.get(key)) ?? 0) + 1;
  await kv.put(key, String(n), { expirationTtl: 172800 });
  return n;
}

export default {
  async fetch(request, env, ctx) {
    if (request.method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });

    // Inject runtime config (secrets) for the shared modules.
    config.geminiApiKey = env.GEMINI_API_KEY ?? '';
    config.model = env.GEMINI_MODEL ?? config.model;
    config.fallbackModel = env.GEMINI_MODEL_FALLBACK ?? config.fallbackModel;
    config.dailyLimitPerUser = Number(env.AI_DAILY_LIMIT ?? config.dailyLimitPerUser);
    config.globalDailyLimit = Number(env.AI_GLOBAL_DAILY_LIMIT ?? config.globalDailyLimit);
    config.appSecret = env.AI_APP_SECRET ?? '';

    const url = new URL(request.url);

    if (request.method === 'GET' && url.pathname === '/health') {
      return json(200, {
        ok: true,
        model: config.model,
        configured: Boolean(config.geminiApiKey),
        dailyLimitPerUser: config.dailyLimitPerUser,
      });
    }

    const userId = (request.headers.get('x-user-id') ?? '').trim().slice(0, 80);
    if (!userId) return json(401, { error: 'missing_user', message: 'Sign in first.' });

    if (config.appSecret && request.headers.get('x-app-secret') !== config.appSecret) {
      return json(403, { error: 'forbidden', message: 'App secret is missing or wrong.' });
    }

    const kv = env.AI_KV;
    const day = pacificDay();
    const userKey = `u:${day}:${userId}`;
    const globalKey = `g:${day}`;

    if (request.method === 'GET' && url.pathname === '/ai/usage') {
      const used = Number((await kv.get(userKey)) ?? 0);
      return json(200, {
        used,
        limit: config.dailyLimitPerUser,
        remaining: Math.max(0, config.dailyLimitPerUser - used),
        resets: 'midnight Pacific time',
      });
    }

    if (request.method === 'POST' && url.pathname === '/ai/chat') {
      let reserved = false;
      try {
        const body = await request.json();
        const modes = new Set(['conversation', 'grammar', 'translate', 'explain', 'roleplay']);
        if (!modes.has(body.mode)) return json(400, { error: 'bad_mode', message: 'Unknown tutor mode.' });
        if (!Array.isArray(body.messages) || !body.messages.length) {
          return json(400, { error: 'bad_request', message: 'No message provided.' });
        }
        if (body.messages.length > 24) {
          return json(400, { error: 'bad_request', message: 'Too many messages.' });
        }

        const used = Number((await kv.get(userKey)) ?? 0);
        const total = Number((await kv.get(globalKey)) ?? 0);
        if (used >= config.dailyLimitPerUser) {
          return json(429, {
            error: 'user_limit',
            message: 'You reached today’s free AI limit. It resets at midnight Pacific time.',
            used,
            limit: config.dailyLimitPerUser,
          });
        }
        if (total >= config.globalDailyLimit) {
          return json(429, {
            error: 'global_limit',
            message: 'The AI tutor is at its free daily capacity. Please come back tomorrow.',
          });
        }
        reserved = true;
        await bump(kv, userKey);
        await bump(kv, globalKey);

        const result = await tutorReply({
          mode: body.mode,
          messages: body.messages,
          nativeLang: body.nativeLang,
          learningLang: body.learningLang,
          level: body.level,
          topic: body.topic,
          scenario: body.scenario,
        });

        const nowUsed = Number((await kv.get(userKey)) ?? used + 1);
        return json(200, {
          ...result,
          usage: {
            used: nowUsed,
            limit: config.dailyLimitPerUser,
            remaining: Math.max(0, config.dailyLimitPerUser - nowUsed),
          },
        });
      } catch (err) {
        if (reserved && !(err instanceof AiError && ['ai_quota', 'ai_blocked'].includes(err.code))) {
          ctx.waitUntil(
            (async () => {
              const u = Math.max(0, Number((await kv.get(userKey)) ?? 1) - 1);
              const g = Math.max(0, Number((await kv.get(globalKey)) ?? 1) - 1);
              await kv.put(userKey, String(u), { expirationTtl: 172800 });
              await kv.put(globalKey, String(g), { expirationTtl: 172800 });
            })(),
          );
        }
        if (err instanceof AiError) {
          return json(err.status ?? 500, { error: err.code, message: err.message, retryable: Boolean(err.retryable) });
        }
        return json(500, { error: 'server_error', message: 'Something went wrong. Please try again.' });
      }
    }

    return json(404, { error: 'not_found' });
  },
};
