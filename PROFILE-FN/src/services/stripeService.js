import Stripe from 'stripe';
import { Databases } from 'node-appwrite';
import { config } from '../config/env.js';
import { createLogger } from '../utils/helpers/logger.js';


export class StripeService {
  constructor(client) {
    this.client = client;
    this.logger = createLogger();
    this.db = new Databases(client);
    this.stripe = new Stripe(config.stripe.apiKey);
  }

  /**
   * Create a Stripe product and price for an event
   */
  async createStripeProduct({ title, description, amount, currency }) {
    const product = await stripe.products.create({
      name: title,
      description,
    });

    const price = await stripe.prices.create({
      unit_amount: amount * 100, // Stripe requires smallest currency unit (e.g., cents)
      currency,
      product: product.id,
    });

    return {
      productId: product.id,
      priceId: price.id,
    };
  }

  /**
   * Update an existing Stripe product
   */
  async updateStripeProduct({ productId, title, description }) {
    return await stripe.products.update(productId, {
      name: title,
      description,
    });
  }

  /**
   * Create a new price for an existing product
   */
  async createNewPrice({ productId, amount, currency }) {
    const price = await stripe.prices.create({
      unit_amount: amount * 100,
      currency,
      product: productId,
    });

    return price.id;
  }

  /**
   * Deactivate old price
   */
  async deactivatePrice({ oldPriceId }) {
    await stripe.prices.update(oldPriceId, {
      active: false
    });
  }
}