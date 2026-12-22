/**
 * Super-light structured logger.
 * - Four levels: debug, info, warn, error
 * - LOG_LEVEL env var controls verbosity  (default = "info")
 * - Adds ISO timestamp + level tag
 * - Auto-color in TTY; degrades gracefully in Cloud logs
 */

export function createLogger({ logFn = console.log, errorFn = console.error } = {}) {
  const LEVELS = ['debug', 'info', 'warn', 'error'];
  const COLORS = {
    debug: 36,
    info: 32,
    warn: 33,
    error: 31,
  };

  const envLevel = process.env.LOG_LEVEL?.toLowerCase() ?? 'info';
  const minIndex = LEVELS.indexOf(envLevel) === -1 ? 1 : LEVELS.indexOf(envLevel);
  const isTTY = process.stdout.isTTY;

  function format(level, ...args) {
    const ts = new Date().toISOString();
    let prefix = `[${ts}] ${level.toUpperCase().padEnd(5)} `;
    if (isTTY) prefix = `\x1b[${COLORS[level]}m${prefix}\x1b[0m`;
    return prefix + args.map((a) => (typeof a === 'object' ? JSON.stringify(a) : a)).join(' ');
  }

  return Object.fromEntries(
    LEVELS.map((level, idx) => [
      level,
      (...args) => {
        if (idx < minIndex) return;
        const output = format(level, ...args);
        (idx >= 2 ? errorFn : logFn)(output);
      },
    ])
  );
}
