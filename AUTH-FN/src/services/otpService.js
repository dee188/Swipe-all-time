import { Client, Databases, ID, Query } from 'node-appwrite';
import { createLogger } from '../utils/helpers/logger.js';
import { SmsService } from '../services/smsService.js';
import { config } from '../config/env.js';


const OTP_EXPIRY_MINUTES = 10;
const MAX_ATTEMPTS = 3;
const RATE_LIMIT_MINUTES = 1;
const OTP_LENGTH = 6;

export class OTPService {
  constructor(client) {
    this.client = client;
    this.db = new Databases(client);
    this.logger = createLogger();
    this.smsService = new SmsService(client);
  }

  /**
   * Generate a new OTP
   */
  generateOTP() {
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    if (otp.length !== OTP_LENGTH) {
      throw new Error('Failed to generate valid OTP');
    }
    return otp;
  }

  /**
   * Validate OTP format
   */
  validateOTP(otp) {
    if (!otp || typeof otp !== 'string' || otp.length !== OTP_LENGTH || !/^\d+$/.test(otp)) {
      throw new Error('Invalid OTP format');
    }
  }

  /**
   * Create and send OTP
   */
  async createAndSendOTP({ phone, type = 'CREATE_ACCOUNT' }) {
    try {
      // Check rate limit
      if (!await this.canResendOTP(phone, type)) {
        throw new Error('Please wait before requesting a new OTP');
      }

      const code = this.generateOTP();
      const expiryTime = new Date(Date.now() + OTP_EXPIRY_MINUTES * 60 * 1000);

      const payload = {
        phone,
        code,
        type,
        attempts: 0,
        expiresAt: expiryTime.toISOString(),
        createdAt: new Date().toISOString()
      }
      
      await this.db.createDocument(
        config.db.id,
        config.db.collections.otp,
        ID.unique(),
        payload
      )
      // .catch(async (err) => {
      //   if (
      //     err instanceof AppwriteException &&
      //     err.code === 409 &&
      //     err.type === 'document_already_exists'
      //   ) {
      //     const existing = await this.db.listDocuments(
      //       config.db.id,
      //       config.db.collections.otp,
      //       [Query.equal('phone', phone)],
      //     );

      //     await Promise.all(
      //       existing.documents.map((doc) =>
      //         this.db.deleteDocument(
      //           config.db.id,
      //           config.db.collections.otp,
      //           doc.$id,
      //         ),
      //       ),
      //     );

      //     return this.db.createDocument(
      //       config.db.id,
      //       config.db.collections.otp,
      //       ID.unique(),
      //       payload
      //     );
      //   }

      //   throw err;
      // });

      await this.smsService.send({
        phone: phone
      });

      console.log(`OTP created and sent to ${phone}`);
      return { expiryMinutes: OTP_EXPIRY_MINUTES };
    } catch (error) {
      console.error('Failed to create and send OTP:', error);
      throw error;
    }
  }

  /**
   * Verify OTP
   */
  async verifyOTP({ phone, code, type = 'CREATE_ACCOUNT' }) {
    try {
      this.validateOTP(code);
      const otpRecord = await this.getLatestOTP(phone, type);
      
      if (!otpRecord) {
        throw new Error('No OTP found for this phone');
      }

      if (otpRecord.attempts >= MAX_ATTEMPTS) {
        throw new Error('Too many attempts. Please request a new OTP');
      }

      if (new Date(otpRecord.expiresAt) < new Date()) {
        await this.deleteOTP(otpRecord.$id);
        throw new Error('OTP has expired');
      }

      if (otpRecord.code !== code) {
        await this.incrementOTPAttempts(otpRecord.$id);
        throw new Error('Invalid OTP');
      }

      await this.deleteOTP(otpRecord.$id);
      console.log(`OTP verified for ${phone}`);
      return true;
    } catch (error) {
      console.error('Failed to verify OTP:', error);
      throw error;
    }
  }

  /**
   * Check if OTP can be resent
   */
  async canResendOTP(phone, type = 'CREATE_ACCOUNT') {
    try {
      const otpRecord = await this.getLatestOTP(phone, type);
      if (!otpRecord) {
        return true;
      }

      const timeSinceLastOTP = Date.now() - new Date(otpRecord.createdAt).getTime();
      const minutesSinceLastOTP = timeSinceLastOTP / (1000 * 60);

      return minutesSinceLastOTP >= RATE_LIMIT_MINUTES;
    } catch (error) {
      console.error('Failed to check OTP resend status:', error);
      throw error;
    }
  }

  /**
   * Resend OTP
   */
  async resendOTP({ phone, type = 'CREATE_ACCOUNT' }) {
    try {
      if (!await this.canResendOTP(phone, type)) {
        throw new Error('Please wait before requesting a new OTP');
      }

      return this.createAndSendOTP({ phone, type });
    } catch (error) {
      console.error('Failed to resend OTP:', error);
      throw error;
    }
  }

  /**
   * Get latest OTP for phone
   */
  async getLatestOTP(phone, type) {
    try {
      const response = await this.db.listDocuments(
        config.db.id,
        config.db.collections.otp,
        [
          Query.equal('phone', phone),
          Query.equal('type', type),
          Query.orderDesc('createdAt'),
          Query.limit(1)
        ]
      );

      this.logger.info(`getLatestOTP ${JSON.stringify(response)}`);
      return response.documents[0] || null;
    } catch (error) {
      console.error('Failed to get latest OTP:', error);
      throw error;
    }
  }

  /**
   * Increment OTP attempts
   */
  async incrementOTPAttempts(otpId) {
    try {
      const otpRecord = await this.db.getDocument(
        config.db.id,
        config.db.collections.otp,
        otpId
      );

      await this.db.updateDocument(
        config.db.id,
        config.db.collections.otp,
        otpId,
        {
          attempts: otpRecord.attempts + 1
        }
      );

      console.log(`Incremented attempts for OTP ${otpId}`);
    } catch (error) {
      console.error('Failed to increment OTP attempts:', error);
      throw error;
    }
  }

  /**
   * Delete OTP
   */
  async deleteOTP(otpId) {
    try {
      await this.db.deleteDocument(
        config.db.id,
        config.db.collections.otp,
        otpId
      );
      console.log(`Deleted OTP ${otpId}`);
    } catch (error) {
      console.error('Failed to delete OTP:', error);
      throw error;
    }
  }

  /**
   * Delete OTP
   */
  async deleteOTPByPhone(otpId) {
    try {
      await this.db.deleteDocument(
        config.db.id,
        config.db.collections.otp,
        otpId
      );
      console.log(`Deleted OTP ${otpId}`);
    } catch (error) {
      console.error('Failed to delete OTP:', error);
      throw error;
    }
  }

  /**
   * Cleanup expired OTPs
   */
  async cleanupExpiredOTPs() {
    try {
      const expiredOTPs = await this.db.listDocuments(
        config.db.id,
        config.db.collections.otp,
        [
          Query.lessThan('expiresAt', new Date().toISOString())
        ]
      );

      for (const otp of expiredOTPs.documents) {
        await this.deleteOTP(otp.$id);
      }

      console.log(`Cleaned up ${expiredOTPs.total} expired OTPs`);
    } catch (error) {
      console.error('Failed to cleanup expired OTPs:', error);
      throw error;
    }
  }
} 