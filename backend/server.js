import http from 'node:http';
import { config } from './src/config.js';
import { tutorReply, AiError } from './src/gemini.js';
import { reserveRequest, refundRequest, getUsage } from './src/store.js';

const PORT = Number(process.env.PORT ?? 8787);
const TUTOR_MODES = new Set(['conversation', 'grammar', 'translate', 'explain', 'roleplay']);

const CORS = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': 'content-type,x-user-id,x-app-secret',
  'access-control-allow-methods': 'GET,POST,OPTIONS',
};

function json(res, status, data) {
  const body = JSON.stringify(data);
  res.writeHead(status, { 'content-type': 'application/json; charset=utf-8', ...CORS });
  res.end(body);
}

function readBody(req, limit = 64 * 1024) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', (chunk) => {
      raw += chunk;
      if (raw.length > limit) {
        reject(new AiError('bad_request', 'Message too large.', 413));
        req.destroy();
      }
    });
    req.on('end', () => {
      try {
        resolve(raw ? JSON.parse(raw) : {});
      } catch {
        reject(new AiError('bad_request', 'Invalid JSON.', 400));
      }
    });
    req.on('error', reject);
  });
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'OPTIONS') {
    res.writeHead(204, CORS);
    return res.end();
  }

  const url = new URL(req.url, `http://${req.headers.host ?? 'localhost'}`);

  if (req.method === 'GET' && url.pathname === '/health') {
    return json(res, 200, {
      ok: true,
      model: config.model,
      fallbackModel: config.fallbackModel,
      configured: Boolean(config.geminiApiKey),
      dailyLimitPerUser: config.dailyLimitPerUser,
    });
  }

  const userId = String(req.headers['x-user-id'] ?? '').trim().slice(0, 80);
  if (!userId) return json(res, 401, { error: 'missing_user', message: 'Sign in first.' });

  if (config.appSecret && req.headers['x-app-secret'] !== config.appSecret) {
    return json(res, 403, { error: 'forbidden', message: 'App secret is missing or wrong.' });
  }

  if (req.method === 'GET' && url.pathname === '/ai/usage') {
    const usage = getUsage(userId);
    return json(res, 200, {
      used: usage.userCount,
      limit: config.dailyLimitPerUser,
      remaining: Math.max(0, config.dailyLimitPerUser - usage.userCount),
      resets: 'midnight Pacific time',
    });
  }

  if (req.method === 'POST' && url.pathname === '/ai/chat') {
    let reserved = false;
    try {
      const body = await readBody(req);

      if (!TUTOR_MODES.has(body.mode)) {
        return json(res, 400, { error: 'bad_mode', message: 'Unknown tutor mode.' });
      }
      if (!Array.isArray(body.messages) || body.messages.length === 0) {
        return json(res, 400, { error: 'bad_request', message: 'No message provided.' });
      }
      if (body.messages.length > 24) {
        return json(res, 400, { error: 'bad_request', message: 'Too many messages in one request.' });
      }

      const gate = reserveRequest(userId, {
        perUser: config.dailyLimitPerUser,
        global: config.globalDailyLimit,
      });
      if (!gate.ok) {
        return json(res, 429, {
          error: gate.reason,
          message:
            gate.reason === 'user_limit'
              ? 'You reached today’s free AI limit. It resets at midnight Pacific time.'
              : 'The AI tutor is at its free daily capacity. Please come back tomorrow.',
          used: gate.used,
          limit: config.dailyLimitPerUser,
        });
      }
      reserved = true;

      const result = await tutorReply({
        mode: body.mode,
        messages: body.messages,
        nativeLang: body.nativeLang,
        learningLang: body.learningLang,
        level: body.level,
        topic: body.topic,
        scenario: body.scenario,
      });

      const usage = getUsage(userId);
      return json(res, 200, {
        ...result,
        usage: {
          used: usage.userCount,
          limit: config.dailyLimitPerUser,
          remaining: Math.max(0, config.dailyLimitPerUser - usage.userCount),
        },
      });
    } catch (err) {
      // Do not charge the user when the AI failed for reasons outside their control.
      if (reserved && !(err instanceof AiError && ['ai_quota', 'ai_blocked'].includes(err.code))) {
        refundRequest(userId);
      }
      if (err instanceof AiError) {
        return json(res, err.status ?? 500, {
          error: err.code,
          message: err.message,
          retryable: Boolean(err.retryable),
        });
      }
      console.error('unexpected', err?.name ?? 'error');
      return json(res, 500, { error: 'server_error', message: 'Something went wrong. Please try again.' });
    }
  }

  return json(res, 404, { error: 'not_found' });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`BhashaBridge AI backend on http://0.0.0.0:${PORT}`);
  console.log(`Model: ${config.model}  |  Free key configured: ${Boolean(config.geminiApiKey)}`);
  if (!config.geminiApiKey) console.log('Add GEMINI_API_KEY in backend/.env (see .env.example).');
});
