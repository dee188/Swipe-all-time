import crypto from 'crypto';
import { ErrorHelper } from './error.js';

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

  static now() { 
    return Math.floor(Date.now() / 1000); 
  }

  static toEpoch(iso) {
    if (!iso) return undefined;
    const ms = Date.parse(iso);
    return Number.isNaN(ms) ? undefined : Math.floor(ms / 1000);
  }

  // converts "HH:MM" → minutes since midnight
  static toMin(t) {
    const [h, m] = t.split(':').map(Number);
    return h * 60 + m;
  }


  static assertNoOverlaps(slots) {
    const byDay = new Map();
    for (const s of slots) {
      const sMin = this.toMin(s.fromTime);
      const eMin = this.toMin(s.toTime);
      if (sMin >= eMin) throw ErrorHelper.badRequest('fromTime must be earlier than toTime');
      const arr = byDay.get(s.day) || [];
      arr.push({ s: sMin, e: eMin });
      byDay.set(s.day, arr);
    }
    for (const [day, arr] of byDay) {
      arr.sort((a,b) => a.s - b.s);
      for (let i = 1; i < arr.length; i++) {
        if (arr[i].s < arr[i-1].e) {
          throw ErrorHelper.badRequest(`overlapping slots on ${day}`);
        }
      }
    }
  }
}
