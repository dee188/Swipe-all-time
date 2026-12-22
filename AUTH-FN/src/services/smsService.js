import { Databases } from 'node-appwrite';
import { config } from '../config/env.js';
import { createLogger } from '../utils/helpers/logger.js';
import twilio from "twilio"

export class SmsService {
  constructor(client) {
    this.client = client;
    this.logger = createLogger();
    this.db = new Databases(client);
  }

  /**
   * Send sms
   */
  async send({ phone }) {
    if(config.twillo.sendSms === "True") {
      const client = twilio(accountSid, authToken);
      const message = await client.messages.create({
        body: `Hey there, here's your SWIPE verification code ${code}`,
        from: config.twillo.twilloNumber,
        to: phone,
      });
    
      this.logger.info(`Twillo sent message to ${phone}`, JSON.stringify(message));
    } else {
      this.logger.info(`Twillo didnt send message to ${phone}`);
    }
  }
}