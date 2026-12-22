
import { UsersService } from '../services/usersService.js';
import { SubscriptionsService } from '../services/subscriptionsService.js';


export function makeInitController(client, log, error) {

  const usersService = new UsersService(client, log, error);
  const subscriptionsService = new SubscriptionsService(client, log, error);

  return {
    /** POST / */
    async handleInit(req, res) {

      // await subscriptionsService.checkSub();
      await usersService.switchToBasic();
      await usersService.resetCount();

      return res.json({ ok: true, ts: Date.now() });
    },
  };
}
