import crypto from 'crypto';
export class DocumentSanitizer {
  /**
   * Filters each document to include only the allowed fields.
   * @param {Array<Object>} documents - Array of document objects from Appwrite.
   * @param {Array<string>} allowedFields - Array of field names to keep.
   * @returns {Array<Object>} Sanitized array of documents.
   */
  static sanitize(documents, allowedFields) {
    if (!allowedFields || allowedFields.length === 0) return documents;

    return documents.map(doc => {
      const filtered = {};
      for (const key of allowedFields) {
        if (key in doc) {
          filtered[key] = doc[key];
        }
      }
      return filtered;
    });
  }

  static generateMatchId(user1, user2) {
    const [u1, u2] = [user1, user2].sort(); // consistent order
    return crypto.createHash('md5').update(`${u1}-${u2}`).digest('hex'); // 32 chars
  }
}


/**
 * Generic retry helper with exponential back-off + jitter.
 *
 * @param  {Function} task            Async fn that returns a value or throws.
 * @param  {Object}   opts
 * @param  {number}   opts.retries    Max attempts (default 3)
 * @param  {number}   opts.minDelay   First delay in ms (default 250)
 * @param  {number}   opts.maxDelay   Ceiling delay in ms (default 10_000)
 * @param  {number}   opts.factor     Backoff factor (default 2)
 * @param  {Function} opts.shouldRetry(err, attempt) → boolean
 * @param  {AbortSignal} opts.signal  Optional abort signal
 */
export async function retry(task, opts = {}) {
  const {
    retries     = 3,
    minDelay    = 250,
    maxDelay    = 10_000,
    factor      = 2,
    shouldRetry = defaultRetry,
    signal
  } = opts;

  let attempt = 0;
  let delay = minDelay;

  while (true) {
    if (signal?.aborted) throw new Error('Retry aborted by signal');

    try {
      return await task(attempt);
    } catch (err) {
      attempt += 1;
      const willRetry = attempt <= retries && shouldRetry(err, attempt);

      if (!willRetry) throw err;

      // Exponential back-off + full-jitter
      const sleep = Math.min(delay, maxDelay);
      delay = Math.min(delay * factor, maxDelay);
      const jitter = Math.random() * sleep;
      await new Promise(r => setTimeout(r, jitter));
    }
  }
}

/** Default: retry network & 5xx / 429 */
function defaultRetry(err, _attempt) {
  if (!err || typeof err !== 'object') return false;
  const code = err.status ?? err.code ?? err.statusCode;
  return (
    err.name === 'FetchError' ||
    code === 'ECONNRESET' ||
    code === 'ETIMEDOUT' ||
    code === 429 ||
    (code >= 500 && code < 600)
  );
}

export function convertHeightToCm(heightStr) {
  // Use a regular expression to capture the feet and inches from the format X’Y”
  const match = heightStr.match(/(\d+)’(\d+)”/);

  // If the format isn't matched, you can decide how to handle it (e.g., throw an error or return null).
  if (!match) {
    throw new Error("Invalid height format. Must be in the form X’Y” (e.g. '5’8”').");
  }

  // Extract feet and inches as integers
  const feet = parseInt(match[1], 10);
  const inches = parseInt(match[2], 10);

  // Calculate total inches
  const totalInches = feet * 12 + inches;

  // Convert total inches to centimeters
  const centimeters = totalInches * 2.54;

  return Number(centimeters.toFixed(1));
}

export function parseHeightToInches(heightStr) {
  const match = heightStr.match(/^(\d+)’(\d+)”$/);
  if (!match) {
    throw new Error(`Invalid height format: ${heightStr}`);
  }
  const feet = parseInt(match[1], 10);
  const inches = parseInt(match[2], 10);
  return feet * 12 + inches;
}

export function getNearExpiryMs(months = 1, from = new Date()) {
  const next = new Date(from);
  next.setMonth(next.getMonth() + months);
  return next - from;
}

export function toMs(v) {
  if (v == null) return 0;
  if (typeof v === 'number') return v < 1e12 ? v * 1000 : v; // secs→ms
  const t = Date.parse(v);
  return Number.isNaN(t) ? 0 : t;
}

export function expiryMs(s) { return toMs(s.expire ?? s.expireAt ?? s.$expire ?? null); }
export function remainingMs(s, now = Date.now()) { return Math.max(0, expiryMs(s) - now); }

// Pick which existing session to reuse (newest or longest remaining)
export function pickExistingSessionToReturn(sessions) {
  return sessions
    .map(s => ({ s, remain: remainingMs(s) }))
    .filter(x => x.remain > 0)
    .sort((a, b) => b.remain - a.remain) // most time left first
    [0]?.s || null;
}

export function generateUsername(fullName) {
  let namePart = fullName
    .trim()
    .split(' ')[0]
    .toLowerCase()
    .replace(/[^a-z0-9]/g, '');

  if (!namePart) namePart = 'user'; // fallback for empty/emoji-only names

  const randomPart = crypto.randomInt(10000, 100000);
  return `${namePart}${randomPart}`;
}
