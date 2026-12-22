import { Client } from 'node-appwrite';

export function initAppwriteClient(req) {
  const dynamicKey = req.headers['x-appwrite-key'];
  return new Client()
    .setEndpoint(process.env.APPWRITE_FUNCTION_API_ENDPOINT)
    .setProject(process.env.APPWRITE_FUNCTION_PROJECT_ID)
    .setKey(process.env.APPWRITE_FUNCTION_API_KEY ?? dynamicKey);   
}