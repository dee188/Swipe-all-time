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

// Helper functions
export function getOptimalGeohashLength(radiusKm) {
  // Adjust based on your accuracy needs
  const precisionMap = [
    { max: 1, length: 7 },   // ~0.61km²
    { max: 5, length: 6 },   // ~2.4km²
    { max: 20, length: 5 },  // ~19.5km²
    { max: Infinity, length: 4 } // ~156km²
  ];
  return precisionMap.find(p => radiusKm <= p.max).length;
}

export async function filterByExactDistance(docs, userLat, userLng, radiusKm) {
  if (!userLat || !userLng) return docs;
  
  return docs.filter(doc => {
    const distance = haversine(
      userLat,
      userLng,
      doc.geo_location.latitude,
      doc.geo_location.longitude
    );
    return distance <= radiusKm;
  });
}

function haversine(lat1, lon1, lat2, lon2) {
  const R = 6371; // Earth radius in km
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLon = (lon2 - lon1) * Math.PI / 180;
  const a = 
    Math.sin(dLat/2) * Math.sin(dLat/2) +
    Math.cos(lat1 * Math.PI / 180) * 
    Math.cos(lat2 * Math.PI / 180) *
    Math.sin(dLon/2) * Math.sin(dLon/2);
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
}