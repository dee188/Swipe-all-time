/**
 * Environment configuration
 * Validates and provides access to environment variables
 */

const requiredEnvVars = [
  'DB_ID',
  'APPWRITE_FUNCTION_API_ENDPOINT',
  'APPWRITE_FUNCTION_PROJECT_ID',
  'IMAGES_BUCKET_ID',
  'OTPS_COLLECTION_ID',
  'PROMPTS_COLLECTION_ID',
  'PROFILES_COLLECTION_ID',
  'PREFERENCES_COLLECTION_ID',
  'LOCATIONS_COLLECTION_ID',
  'TWILIO_ACCOUNT_SID',
  'TWILIO_AUTH_TOKEN',
  'TWILIO_NUMBER',
  'SEND_SMS',
];

export function validateEnv() {
  const missing = requiredEnvVars.filter(varName => !process.env[varName]);
  
  if (missing.length > 0) {
    throw new Error(`Missing required environment variables: ${missing.join(', ')}`);
  }

  // // Validate SMTP configuration
  // const port = parseInt(process.env.SMTP_PORT);
  // if (isNaN(port) || port < 1 || port > 65535) {
  //   throw new Error('Invalid SMTP_PORT value');
  // }

  // if (!['true', 'false'].includes(process.env.SMTP_SECURE)) {
  //   throw new Error('SMTP_SECURE must be either "true" or "false"');
  // }

  // // Validate email configuration
  // const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  // if (!emailRegex.test(process.env.EMAIL_FROM)) {
  //   throw new Error('Invalid EMAIL_FROM value');
  // }
  // if (!emailRegex.test(process.env.SUPPORT_EMAIL)) {
  //   throw new Error('Invalid SUPPORT_EMAIL value');
  // }

  // // Validate storage configuration
  // if (!process.env.IMAGES_BUCKET_ID) {
  //   throw new Error('IMAGES_BUCKET_ID is required');
  // }

  // // Validate open router configuration
  // if (!process.env.OPENROUTER_API_KEY?.startsWith('sk-or-')) {
  //   throw new Error('Invalid OPENROUTER_API_KEY');
  // }
}

export const config = {
  endpoint: process.env.APPWRITE_FUNCTION_API_ENDPOINT,
  projectId: process.env.APPWRITE_FUNCTION_PROJECT_ID,
  db: {
    id: process.env.DB_ID,
    collections: {
      otp: process.env.OTPS_COLLECTION_ID,
      prompts: process.env.PROMPTS_COLLECTION_ID,
      profiles: process.env.PROFILES_COLLECTION_ID,
      locations: process.env.LOCATIONS_COLLECTION_ID,
      preferences: process.env.PREFERENCES_COLLECTION_ID,
    },
    buckets: {
      images: process.env.IMAGES_BUCKET_ID,
    }
  },
  twillo: {
    accountSid: process.env.TWILIO_ACCOUNT_SID,
    authToken: process.env.TWILIO_AUTH_TOKEN,
    twilloNumber: process.env.TWILIO_NUMBER,
    sendSms: process.env.SEND_SMS,
  }
  
  // models: {
  //   primary: process.env.PRIMARY_MODEL,
  //   fallback: process.env.FALLBACK_MODEL,
  //   embedding: process.env.EMBEDDING_MODEL,
  // },
  // gemini: {
  //   key: process.env.GEMINI_API_KEY
  // },
  // openAi: {
  //   key: process.env.OPENAI_API_KEY,
  //   baseURL: process.env.OPENAI_BASE_URL,
  //   organizationId: process.env.OPENAI_ORGANIZATION_ID
  // },
  // openRouter: {
  //   key: process.env.OPENROUTER_API_KEY,
  //   baseURL: process.env.OPENROUTER_BASE_URL, 
  // },
  // pinecone: {
  //   key: process.env.PINECONE_API_KEY,
  //   index: process.env.PINECONE_INDEX_NAME
  // },
  // storage: {
  //   bucketId: process.env.IMAGES_BUCKET_ID
  // }
}; 