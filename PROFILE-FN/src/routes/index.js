// routes/index.js

/**
 * Match request URL against route pattern
 */

function matchRoute(url, pattern) {
  const urlParts = url.split('/').filter(Boolean);
  const patternParts = pattern.split('/').filter(Boolean);

  if (urlParts.length !== patternParts.length) {
    return null;
  }

  const params = {};
  for (let i = 0; i < patternParts.length; i++) {
    if (patternParts[i].startsWith(':')) {
      params[patternParts[i].slice(1)] = urlParts[i];
    } else if (patternParts[i] !== urlParts[i]) {
      return null;
    }
  }

  return params;
}

/**
 * Route request to appropriate handler
 */
export async function routeRequest(req, res, routes) {
  const path = req.url;

  // Find matching route
  const route = routes.find(r => 
    r.method === req.method && 
    matchRoute(path, r.matcher)
  );

  if (!route) {
    return res.json({
      success: false,
      message: 'Route not found'
    }, 404);
  }

  try {
    // Add route parameters to request
    req.params = matchRoute(path, route.matcher);

    const fns = route.handlers || [route.handler];
    for (const fn of fns) {
      const maybeResponse = await fn(req, res);
      // if a handler returns a response or writes to res, you can break early
      if (maybeResponse !== undefined) {
        return maybeResponse;
      }
    }

    // Call route handler
    return await route.handler(req, res);
  } catch (err) {
    console.error('Route handler error:', err);
    return res.json({
      success: false,
      message: 'Internal server error'
    }, 500);
  }
}
