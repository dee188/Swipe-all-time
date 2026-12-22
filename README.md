# SoulSwipe V2 Cloud Functions

Three Appwrite serverless functions powering the SoulSwipe V2 backend.

## Overview

| Function | Description |
|---|---|
| **AUTH-FN** | Authentication (OTP, login, password reset), onboarding, profile management, prompts, images, preferences, settings |
| **PROFILE-FN** | Matches, conversations, messaging, events, goals, therapists, stories, blogs, reviews, notifications, presence, Agora token generation |
| **SVC3-FN** | Subscription and user management services |

## Prerequisites

- Node.js (v18+)
- [Appwrite CLI](https://appwrite.io/docs/tooling/command-line/installation)
- An Appwrite project with database collections and storage buckets configured

## Setup

Each function is an independent Appwrite function. To set up:

```bash
cd AUTH-FN    # or PROFILE-FN, SVC3-FN
npm install
```

Create a `.env` file in each function directory with the required variables (see below).

## Environment Variables

### AUTH-FN

| Variable | Description |
|---|---|
| `APPWRITE_FUNCTION_API_ENDPOINT` | Appwrite API endpoint |
| `APPWRITE_FUNCTION_PROJECT_ID` | Appwrite project ID |
| `DB_ID` | Database ID |
| `IMAGES_BUCKET_ID` | Storage bucket for profile images |
| `OTPS_COLLECTION_ID` | OTP collection |
| `PROMPTS_COLLECTION_ID` | Prompts collection |
| `PROFILES_COLLECTION_ID` | Profiles collection |
| `PREFERENCES_COLLECTION_ID` | Preferences collection |
| `LOCATIONS_COLLECTION_ID` | Locations collection |
| `TWILIO_ACCOUNT_SID` | Twilio account SID |
| `TWILIO_AUTH_TOKEN` | Twilio auth token |
| `TWILIO_NUMBER` | Twilio phone number |
| `SEND_SMS` | Enable/disable SMS sending |

### PROFILE-FN

| Variable | Description |
|---|---|
| `APPWRITE_FUNCTION_API_ENDPOINT` | Appwrite API endpoint |
| `APPWRITE_FUNCTION_PROJECT_ID` | Appwrite project ID |
| `DB_ID` | Database ID |
| `IMAGES_BUCKET_ID` | Storage bucket for images |
| `EVENTS_BUCKET_ID` | Storage bucket for events |
| `STORIES_BUCKET_ID` | Storage bucket for stories |
| `BLOGS_BUCKET_ID` | Storage bucket for blogs |
| `OTPS_COLLECTION_ID` | OTP collection |
| `GOALS_COLLECTION_ID` | Goals collection |
| `STATS_COLLECTION_ID` | Stats collection |
| `PROMPTS_COLLECTION_ID` | Prompts collection |
| `PROFILES_COLLECTION_ID` | Profiles collection |
| `PREFERENCES_COLLECTION_ID` | Preferences collection |
| `LOCATIONS_COLLECTION_ID` | Locations collection |
| `LOGS_COLLECTION_ID` | Logs/notifications collection |
| `EVENTS_COLLECTION_ID` | Events collection |
| `SWIPES_COLLECTION_ID` | Swipes collection |
| `REPORTS_COLLECTION_ID` | Reports collection |
| `MATCHES_COLLECTION_ID` | Matches collection |
| `STORIES_COLLECTION_ID` | Stories collection |
| `MESSAGES_COLLECTION_ID` | Messages collection |
| `PRESENCES_COLLECTION_ID` | Presences collection |
| `NOTIFICATIONS_COLLECTION_ID` | Notifications collection |
| `CONVERSATIONS_COLLECTION_ID` | Conversations collection |
| `STORY_VIEWERS_COLLECTION_ID` | Story viewers collection |
| `EVENTS_COUNTRIES_COLLECTION_ID` | Event countries collection |
| `EVENTS_MEMBERSHIP_COLLECTION_ID` | Event membership collection |
| `THERAPIST_OFFERS_COLLECTION_ID` | Therapist offers collection |
| `THERAPIST_BOOKINGS_COLLECTION_ID` | Therapist bookings collection |
| `THERAPIST_PROFILES_COLLECTION_ID` | Therapist profiles collection |
| `THERAPIST_AVAILABILITY_COLLECTION_ID` | Therapist availability collection |
| `OPENAI_ORGANIZATION_ID` | OpenAI organization ID |
| `OPENAI_API_KEY` | OpenAI API key |
| `EMBEDDINGS_MODEL` | Embeddings model name |
| `PINECONE_INDEX` | Pinecone index name |
| `PINECONE_API_KEY` | Pinecone API key |
| `AGORA_APP_ID` | Agora app ID (video/voice calls) |
| `AGORA_APP_CERTIFICATE` | Agora app certificate |
| `STRIPE_API_KEY` | Stripe API key |

### SVC3-FN

| Variable | Description |
|---|---|
| `APPWRITE_FUNCTION_API_ENDPOINT` | Appwrite API endpoint |
| `APPWRITE_FUNCTION_PROJECT_ID` | Appwrite project ID |
| `DB_ID` | Database ID |
| `PROFILES_COLLECTION_ID` | Profiles collection |

## Deployment

Deploy each function using the Appwrite CLI:

```bash
cd AUTH-FN    # or PROFILE-FN, SVC3-FN
appwrite deploy function
```

Each function's entry point is `src/main.js`.
