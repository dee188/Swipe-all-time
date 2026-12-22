import pLimit from 'p-limit';
import { Users, Query } from 'node-appwrite';


export class UsersService {
  constructor(client, log, error) {
    this.client = client;
    this.users = new Users(client);
    this.log = log;
    this.error = error;
  }

  async switchToBasic() {
    const CONCURRENCY_LIMIT = 10;
    const MAX_BATCH = 100;
    const limit = pLimit(CONCURRENCY_LIMIT);
    const twoWeeksAgo = new Date(Date.now() - 14 * 24 * 60 * 60 * 1000);
    let cursor = undefined;
    let updatedCount = 0;
    let failedCount = 0;

    while (true) {
      let userList;

      try {
        const queries = [Query.limit(MAX_BATCH)];
        if (cursor) queries.push(Query.cursorAfter(cursor));

        userList = await this.users.list(queries);
      } catch (err) {
        this.error('Failed to fetch users list', err);
        break;
      }

      const users = userList.users;

      if (!users.length) break;

      const results = await Promise.allSettled(
        users.map((user) =>
          limit(async () => {
            const hasTrialLabel = Array.isArray(user.labels) && user.labels.includes('TrialUser');
            const createdAt = new Date(user.$createdAt);

            if (!hasTrialLabel || createdAt > twoWeeksAgo) return;

            try {
              // ✅ Replace label with "User"
              await this.users.updateLabels(user.$id, ['BasicUser']);

              // ✅ Optionally update preferences (if needed)
              await this.users.updatePrefs(user.$id, {
                dailyLikes: 10,
                dailySwipes: 10,
                advancedFilters: false,
              });

              this.log(`Updated user ${user.$id} from Trial to User`);

              updatedCount++;
            } catch (err) {
              this.error(`Error updating user ${user.$id}`, err);
              failedCount++;
            }
          })
        )
      );

      // Advance the cursor
      if (users.length < MAX_BATCH) break;
      cursor = users[users.length - 1].$id;
    }

    // Final logging for results
    this.log(`✅ Finished: ${updatedCount} users switched from Trial to User.`);
    this.log(`❌ Failed: ${failedCount} users failed to update.`);
    return { updatedCount, failedCount };
  }

  async resetCount() {
    const CONCURRENCY_LIMIT = 10;
    const MAX_BATCH = 100;
    const limit = pLimit(CONCURRENCY_LIMIT);
    let cursor = undefined;
    let updatedCount = 0;

    // Check if 24 hours have passed since the last reset
    const now = new Date();
    const oneDayInMillis = 24 * 60 * 60 * 1000; // 24 hours in milliseconds
    if (this.lastResetTimestamp && now - this.lastResetTimestamp < oneDayInMillis) {
      this.log('Reset count has already been triggered in the last 24 hours. Skipping...');
      return 0;
    }

    while (true) {
      let userList;

      try {
        // Pagination setup: querying only the users with "User" label
        const queries = [Query.limit(MAX_BATCH)];
        if (cursor) queries.push(Query.cursorAfter(cursor));

        userList = await this.users.list(queries);
      } catch (err) {
        this.error('Failed to fetch users list', err);
        break;
      }

      const users = userList.users;

      if (!users.length) break;

      const results = await Promise.allSettled(
        users.map((user) =>
          limit(async () => {
            const hasUserLabel = Array.isArray(user.labels) && user.labels.includes('User');
            const createdAt = new Date(user.$createdAt);

            if (!hasUserLabel) return;

            try {
              // ✅ Update user preferences (reset dailyLikes and dailySwipes)
              await this.users.updatePrefs(user.$id, {
                dailyLikes: 10,
                dailySwipes: 10,
                advancedFilters: false, // Reset other preferences if needed
              });

              this.log(`Reset preferences for user ${user.$id}`);
              updatedCount++;
            } catch (err) {
              this.error(`Error updating preferences for user ${user.$id}`, err);
            }
          })
        )
      );

      // Log results
      results.forEach((result, i) => {
        if (result.status === 'rejected') {
          this.error(`Failed to reset preferences for user ${users[i].$id}`, result.reason);
        }
      });

      // Move to the next page of users if there are more to process
      if (users.length < MAX_BATCH) break;
      cursor = users[users.length - 1].$id;
    }

    // Update last reset timestamp to the current time
    this.lastResetTimestamp = now;

    this.log(`✅ Finished: Reset preferences for ${updatedCount} users.`);
    return updatedCount;
  }
}