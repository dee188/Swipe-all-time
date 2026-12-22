import pLimit from 'p-limit';
import { Databases, Query } from 'node-appwrite';
import { config } from '../config/env.js';

export class SubscriptionsService {
  constructor(client, log, error) {
    this.log = log;
    this.error = error;
    this.client = client;
    this.db = new Databases(client);
  }

  async checkSub() {
    const databaseId = config.db.id;
    const subscriptionsCollection = config.db.collections.subscriptions;
    const MAX_BATCH = 100;
    const CONCURRENCY_LIMIT = 20;
    const now = new Date().toISOString();

    const limit = pLimit(CONCURRENCY_LIMIT);
    let totalExpired = 0;
    let failedCount = 0;
    let cursor = undefined;

    while (true) {
      const queries = [
        Query.equal('status', 'Active'),
        Query.lessThanEqual('endDate', now),
        Query.limit(MAX_BATCH),
      ];
      if (cursor) queries.push(Query.cursorAfter(cursor));

      let docs;
      try {
        const response = await this.db.listDocuments(databaseId, subscriptionsCollection, queries);
        docs = response.documents;

        if (!docs.length) break;

        const results = await Promise.allSettled(
          docs.map((sub) =>
            limit(() =>
              this.db.updateDocument(databaseId, subscriptionsCollection, sub.$id, {
                status: 'Expired',
              })
            )
          )
        );

        // Count successful expirations and track failures
        totalExpired += results.filter(r => r.status === 'fulfilled').length;
        results.forEach((result, i) => {
          if (result.status === 'rejected') {
            this.error(`Failed to expire subscription ${docs[i].$id}`, result.reason);
            failedCount++;
          }
        });

        // Move to next page
        if (docs.length < MAX_BATCH) break;
        cursor = docs[docs.length - 1].$id;

      } catch (err) {
        this.error('Error fetching or processing subscriptions', err);
        break;
      }
    }

    // Final logs
    this.log(`Expired ${totalExpired} subscriptions, ${failedCount} failed.`);
    return { totalExpired, failedCount };
  }
}
