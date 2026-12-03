// The only place that talks to Google Generative Language API.
import { config } from './config.js';
import { buildSystemPrompt, langName } from './prompts.js';

export class AiError extends Error {
  constructor(code, message, status = 502, extra = {}) {
    super(message);
    this.code = code;
    this.status = status;
    Object.assign(this, extra);
  }
}

function sanitize(text, max = 1600) {
  if (typeof text !== 'string') return '';
  return text.replace(/\u0000/g, '').trim().slice(0, max);
}

function parseModelJson(raw) {
  const text = (raw || '').trim();
  // Models sometimes wrap JSON in fences even when asked not to.
  const unfenced = text.replace(/^```(?:json)?\s*/i, '').replace(/```$/i, '').trim();
  try {
    const parsed = JSON.parse(unfenced);
    const suggestions = Array.isArray(parsed.suggestions)
      ? parsed.suggestions.filter((s) => typeof s === 'string').slice(0, 3).map((s) => sanitize(s, 120))
      : [];
    return {
      reply: sanitize(parsed.reply),
      translation: sanitize(parsed.translation, 800),
      note: sanitize(parsed.note, 400),
      suggestions,
    };
  } catch {
    // Fallback: show the raw answer rather than breaking the conversation.
    return { reply: sanitize(text), translation: '', note: '', suggestions: [] };
  }
}

async function callModel({ model, systemPrompt, history, signal }) {
  const url = `${config.apiBase}/models/${encodeURIComponent(model)}:generateContent`;
  const body = {
    systemInstruction: { parts: [{ text: systemPrompt }] },
    contents: history,
    generationConfig: {
      temperature: 0.8,
      topP: 0.95,
      maxOutputTokens: 700,
      responseMimeType: 'application/json',
      // Thinking tokens waste our small free quota; 0 keeps replies fast/cheap.
      thinkingConfig: { thinkingBudget: 0 },
    },
    // We do not use Google Search grounding: it is a paid feature and would
    // increase cost. Keep it off deliberately.
  };

  const res = await fetch(url, {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      'x-goog-api-key': config.geminiApiKey,
    },
    body: JSON.stringify(body),
    signal,
  });

  const data = await res.json().catch(() => ({}));

  if (!res.ok) {
    const detail = data?.error?.message ?? `HTTP ${res.status}`;
    // Pass quota errors through with a friendly code.
    if (res.status === 429) {
      throw new AiError('ai_quota', 'The AI tutor is very busy right now. Please try again later.', 429, {
        retryable: true,
      });
    }
    throw new AiError('ai_upstream', detail.slice(0, 300), 502, { retryable: true });
  }

  const parts = data?.candidates?.[0]?.content?.parts ?? [];
  const raw = parts.map((p) => p.text ?? '').join('\n');
  if (!raw.trim()) {
    const blocked = data?.promptFeedback?.blockReason;
    if (blocked) {
      throw new AiError('ai_blocked', 'That message could not be answered. Let us try a different topic.', 422);
    }
    throw new AiError('ai_empty', 'The AI tutor did not answer. Please try again.', 502, { retryable: true });
  }
  return parseModelJson(raw);
}

/**
 * @param {object} p
 * @param {string} p.mode
 * @param {Array<{role:'user'|'model',text:string}>} p.messages
 */
export async function tutorReply(p) {
  if (!config.geminiApiKey) {
    throw new AiError(
      'ai_not_configured',
      'AI tutor is not configured yet. The server is missing GEMINI_API_KEY.',
      503,
    );
  }

  const history = (p.messages || [])
    .filter((m) => m && typeof m.text === 'string' && m.text.trim())
    .slice(-12)
    .map((m) => ({
      role: m.role === 'model' ? 'model' : 'user',
      parts: [{ text: sanitize(m.text, 4000) }],
    }));
  if (!history.length) throw new AiError('bad_request', 'No message provided.', 400);

  const systemPrompt = buildSystemPrompt({
    mode: p.mode,
    nativeLang: p.nativeLang,
    learningLang: p.learningLang,
    level: p.level,
    topic: p.topic,
    scenario: p.scenario,
  });

  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), 30_000);
  try {
    try {
      return {
        ...(await callModel({ model: config.model, systemPrompt, history, signal: controller.signal })),
        model: config.model,
        nativeLanguage: langName(p.nativeLang),
        learningLanguage: langName(p.learningLang),
      };
    } catch (err) {
      // One quiet retry on the fallback model for upstream hiccups, never for quota.
      const canFallback =
        config.fallbackModel &&
        config.fallbackModel !== config.model &&
        (err.code === 'ai_upstream' || err.code === 'ai_empty');
      if (!canFallback) throw err;
      return {
        ...(await callModel({ model: config.fallbackModel, systemPrompt, history, signal: controller.signal })),
        model: config.fallbackModel,
        nativeLanguage: langName(p.nativeLang),
        learningLanguage: langName(p.learningLang),
      };
    }
  } catch (err) {
    if (err.name === 'AbortError') {
      throw new AiError('ai_timeout', 'The AI tutor took too long. Please try again.', 504, { retryable: true });
    }
    throw err;
  } finally {
    clearTimeout(timer);
  }
}
