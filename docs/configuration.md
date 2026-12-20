# Configuration & Services

## 1. Runtime Config (`config/app_config.json`)

`ConfigReader.initialize()` loads `config/app_config.json` at startup (bundled as a Flutter asset in `pubspec.yaml`).

| Key | Purpose |
| --- | --- |
| `hiveStorage` | Local Hive box identifier (`"app_hive"`). |
| `api_token` | Backend API token. |
| `google_maps_api_key` | Google Maps / Places API key. |
| `stripe_live` | Stripe live publishable key (`pk_live_...`) used in `lib/main.dart`. |
| `stripe_sc_live` | Stripe live secret key (placeholder in repo; set locally). |
| `stripe_test` | Stripe test publishable key (`pk_test_...`). |
| `stripe_sc_test` | Stripe test secret key (placeholder in repo; set locally). |

> **Security:** Secret keys (`stripe_sc_live`, `stripe_sc_test`) are replaced with placeholders in the repository. Populate them only in your local untracked environment or inject them via a secure build/runtime mechanism—never commit live secret keys.

## 2. Payment Configs

- **Google Pay:** `assets/gpay.json`
- **Apple Pay:** `assets/applepay.json`
- **Merchant ID (iOS):** `merchant.com.jidnations.swipe` (configured in `lib/main.dart`)

## 3. Appwrite & Agora (`lib/core/api_handler/constants.dart`)

`ApiConstants` defines the identifiers for:
- **Appwrite:** `projectId`, `swipeDB`, storage buckets (`profileBucketId`, `audioBucketId`, `eventBucketId`, `chatBucketId`, `storiesBucketId`), collections (`conversationCollectionId`, `messageCollectionId`, `presencesCollectionId`, `matchCollectionId`, `swipeCollectionId`, `userProfileCollection`, `notificationCollection`, `storiesCollectionId`, `storyViewersCollectionId`), and `fcmProvider` / `paymentReceiverId`.
- **Agora:** `agoraChannel`, `agoraAppId`, and `agoraToken` (used for RTC calls and Agora Chat SDK initialization).

## 4. Firebase

- Configuration is stored in `firebase.json` and `lib/firebase_options.dart`.
- Initialization and background isolate setup (`configureFirebaseForIsolate()`) are handled in `lib/firebase_init.dart`.

## 5. App Identifiers (`pubspec.yaml`)

- **Android:** `com.jidnation.swipe` (`soulswipe`)
- **iOS:** `com.jidnations.swipe` (`soulswipe`)
