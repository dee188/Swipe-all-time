// requestHandler.js

import { parse } from 'url';

/**
 * Normalize request URL and parse query parameters
 */
export function normalizeRequest(req) {
  const { pathname, query } = parse(req.url, true);
  const url = (pathname.endsWith('/') && pathname.length > 1)
    ? pathname.replace(/\/+$/, '')
    : pathname;
  
  req.url = url;
  req.query = query;
  return req;
}

/**
 * Handle CORS preflight requests
 */
export function handleCors(req, res) {
  if (req.method === 'OPTIONS') {
    return res.empty();
  }
  return null;
}

/**
 * Create error response
 */
export function createErrorResponse(error, statusCode = 500) {
  return {
    statusCode,
    statusMessage: statusCode === 500 ? "internal server error" : "bad request",
    message: error.message || "An unexpected error occurred"
  };
} 