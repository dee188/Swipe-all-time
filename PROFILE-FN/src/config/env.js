/**
 * Environment configuration
 * Validates and provides access to environment variables
 */

const requiredEnvVars = [
  'DB_ID',
  'APPWRITE_FUNCTION_API_ENDPOINT',
  'APPWRITE_FUNCTION_PROJECT_ID',
  'IMAGES_BUCKET_ID',
  'EVENTS_BUCKET_ID',
  'STORIES_BUCKET_ID',
  'OTPS_COLLECTION_ID',
  'GOALS_COLLECTION_ID',
  'STATS_COLLECTION_ID',
  'PROMPTS_COLLECTION_ID',
  'PROFILES_COLLECTION_ID',
  'PREFERENCES_COLLECTION_ID',
  'LOCATIONS_COLLECTION_ID',
  'OPENAI_ORGANIZATION_ID',
  'OPENAI_API_KEY',
  'EMBEDDINGS_MODEL',
  'PINECONE_INDEX',
  'PINECONE_API_KEY',
  'AGORA_APP_ID',
  'STRIPE_API_KEY',
  'BLOGS_BUCKET_ID',
  'LOGS_COLLECTION_ID',
  'AGORA_APP_CERTIFICATE',
  'EVENTS_COLLECTION_ID',
  'SWIPES_COLLECTION_ID',
  'REPORTS_COLLECTION_ID',
  'MATCHES_COLLECTION_ID',
  'STORIES_COLLECTION_ID',
  'MESSAGES_COLLECTION_ID',
  'PRESENCES_COLLECTION_ID',
  'NOTIFICATIONS_COLLECTION_ID',
  'CONVERSATIONS_COLLECTION_ID',
  'STORY_VIEWERS_COLLECTION_ID',
  'EVENTS_COUNTRIES_COLLECTION_ID',
  'EVENTS_MEMBERSHIP_COLLECTION_ID',
  'THERAPIST_OFFERS_COLLECTION_ID',
  'THERAPIST_BOOKINGS_COLLECTION_ID',
  'THERAPIST_PROFILES_COLLECTION_ID',
  'THERAPIST_AVAILABILITY_COLLECTION_ID',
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
      logs: process.env.LOGS_COLLECTION_ID,
      stats: process.env.STATS_COLLECTION_ID,
      goals: process.env.GOALS_COLLECTION_ID,
      events: process.env.EVENTS_COLLECTION_ID,
      swipes: process.env.SWIPES_COLLECTION_ID,
      reports: process.env.REPORTS_COLLECTION_ID,
      reviews: process.env.REVIEWS_COLLECTION_ID,
      matches: process.env.MATCHES_COLLECTION_ID,
      stories: process.env.STORIES_COLLECTION_ID,
      prompts: process.env.PROMPTS_COLLECTION_ID,
      profiles: process.env.PROFILES_COLLECTION_ID,
      messages: process.env.MESSAGES_COLLECTION_ID,
      selfHelp: process.env.SELFHELP_COLLECTION_ID,
      presences: process.env.PRESENCES_COLLECTION_ID,
      locations: process.env.LOCATIONS_COLLECTION_ID,
      preferences: process.env.PREFERENCES_COLLECTION_ID,
      storyViewers: process.env.STORY_VIEWERS_COLLECTION_ID,
      notifications: process.env.NOTIFICATIONS_COLLECTION_ID,
      conversations: process.env.CONVERSATIONS_COLLECTION_ID,
      goalsMembers: process.env.GOALS_MEMBERSHIP_COLLECTION_ID,
      eventsMembers: process.env.EVENTS_MEMBERSHIP_COLLECTION_ID,
      eventCountries: process.env.EVENTS_COUNTRIES_COLLECTION_ID,
      therapistProfiles: process.env.THERAPIST_PROFILES_COLLECTION_ID,
      therapistAvailability: process.env.THERAPIST_AVAILABILITY_COLLECTION_ID,
      therapistBookings: process.env.THERAPIST_BOOKINGS_COLLECTION_ID,
      therapistOffers: process.env.THERAPIST_OFFERS_COLLECTION_ID,
    },
    buckets: {
      blogs: process.env.BLOGS_BUCKET_ID,
      events: process.env.EVENTS_BUCKET_ID,
      images: process.env.IMAGES_BUCKET_ID,
      stories: process.env.STORIES_BUCKET_ID,
    }
  },
  stripe: {
    apiKey: process.env.STRIPE_API_KEY,
  },
  agora: {
    appId: process.env.AGORA_APP_ID,
    appCert: process.env.AGORA_APP_CERTIFICATE
  },
  openAI: {
    apiKey: process.env.OPENAI_API_KEY,
    organization: process.env.OPENAI_ORGANIZATION_ID, 
  },
  models: {
    embeddings: process.env.EMBEDDINGS_MODEL, 
  },
  pinecone: {
    apiKey: process.env.PINECONE_API_KEY, 
    index: process.env.PINECONE_INDEX, 
    namespace: process.env.PINECONE_NAMESPACE, 
  }
}; 