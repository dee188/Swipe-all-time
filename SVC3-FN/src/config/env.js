/**
 * Environment configuration
 * Validates and provides access to environment variables
 */

const requiredEnvVars = [
  'DB_ID',
  'PROFILES_COLLECTION_ID',
];

export function validateEnv() {
  const missing = requiredEnvVars.filter(varName => !process.env[varName]);
  
  if (missing.length > 0) {
    throw new Error(`Missing required environment variables: ${missing.join(', ')}`);
  }
}

export const config = {
  endpoint: process.env.APPWRITE_FUNCTION_API_ENDPOINT,
  projectId: process.env.APPWRITE_FUNCTION_PROJECT_ID,
  db: {
    id: process.env.DB_ID,
    collections: {
      profiles: process.env.PROFILES_COLLECTION_ID,
    },
  },
}; 