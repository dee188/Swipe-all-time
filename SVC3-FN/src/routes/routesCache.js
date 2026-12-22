/**
 * Route blueprints that never change once the container is warm.
 * Each object contains:
 *   • method
 *   • matcher
 *   • (optional)  handlers   – static middle-wares
 *   • handlerFactory(deps)   – returns the real handler, bound to fresh controllers
 *
 *  NOTE: nothing inside handlerFactory should depend on req/res
 *        – it only closes over the per-request controllers passed in `deps`.
 */

import { sysHandler }    from '../middleware/sysHandler.js';
import { authHandler }   from '../middleware/authHandler.js';
import { teamContext }   from '../middleware/teamContext.js';

let ROUTE_FACTORIES;   // survives as long as the function instance is warm

export function getRouteFactories(log, error) {
  if (ROUTE_FACTORIES) return ROUTE_FACTORIES;  // warm invocation – reuse

  /* -------- static, once-per-cold-start initialisation -------- */
  const sysMw  = sysHandler(log, error);
  const authMw = authHandler(log, error);
  const teamMw = teamContext(log, error);

  ROUTE_FACTORIES = [

    /* ---------- Health ---------- */
    {
      method:  'POST',
      matcher: '/',
      handlers: [],
      handlerFactory: ({ initCtrl }) => initCtrl.handleInit.bind(initCtrl),
    },
  ];

  return ROUTE_FACTORIES;
}
