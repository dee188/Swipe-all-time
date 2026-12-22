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