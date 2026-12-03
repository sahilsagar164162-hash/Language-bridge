// Daily usage counters. In local dev they are kept in a JSON file.
// On Cloudflare Workers the same logic runs on KV (see worker.js).
import fs from 'node:fs';
import path from 'node:path';

const DATA_DIR = process.env.DATA_DIR ?? path.join(process.cwd(), 'data');
const FILE = path.join(DATA_DIR, 'usage.json');

function pacificDayKey(now = new Date()) {
  // Gemini's daily quota resets at midnight Pacific time.
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'America/Los_Angeles',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(now);
}

function readAll() {
  try {
    return JSON.parse(fs.readFileSync(FILE, 'utf8'));
  } catch {
    return {};
  }
}

function writeAll(db) {
  fs.mkdirSync(DATA_DIR, { recursive: true });
  const tmp = `${FILE}.tmp`;
  fs.writeFileSync(tmp, JSON.stringify(db));
  fs.renameSync(tmp, FILE);
}

export function getUsage(userId, now = new Date()) {
  const day = pacificDayKey(now);
  const db = readAll();
  const row = db[day] ?? { total: 0, users: {} };
  return {
    day,
    userCount: row.users?.[userId] ?? 0,
    total: row.total ?? 0,
  };
}

/**
 * Atomically (best effort, single process) reserve one request.
 * Returns { ok: true, used, remaining } or { ok: false, reason }.
 */
export function reserveRequest(userId, { perUser, global }) {
  const day = pacificDayKey();
  const db = readAll();
  const row = db[day] ?? { total: 0, users: {} };
  row.users ??= {};

  if ((row.total ?? 0) >= global) {
    return { ok: false, reason: 'global_limit', used: 0, remaining: 0 };
  }
  const used = row.users[userId] ?? 0;
  if (used >= perUser) {
    return { ok: false, reason: 'user_limit', used, remaining: 0 };
  }

  row.users[userId] = used + 1;
  row.total = (row.total ?? 0) + 1;

  // Keep the file small: drop anything older than 3 days.
  for (const key of Object.keys(db)) if (key < day && key < pacificDayKey(new Date(Date.now() - 3 * 864e5))) delete db[key];
  db[day] = row;
  writeAll(db);

  return {
    ok: true,
    used: used + 1,
    remaining: Math.max(0, perUser - used - 1),
  };
}

export function refundRequest(userId, now = new Date()) {
  const day = pacificDayKey(now);
  const db = readAll();
  const row = db[day];
  if (!row) return;
  if (row.users?.[userId] > 0) row.users[userId] -= 1;
  if (row.total > 0) row.total -= 1;
  writeAll(db);
}

export { pacificDayKey };
