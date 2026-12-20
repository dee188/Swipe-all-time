# SoulSwipe (`swipe`)

A Flutter social and wellbeing application built with Riverpod, Appwrite, Firebase, Agora, and Stripe.

## Features

- **Authentication & Verification** — Account onboarding, phone verification, and ML Kit face/liveness checks (`lib/modules/authentication`, `lib/core/liveliness`).
- **Matching & Swiping** — Discovery, swipes, matches, and location-based filtering (`lib/modules/home`, `lib/modules/matches`, `lib/core/location`).
- **Real-Time Chat & Calls** — Conversations, messaging, audio bubbles, and Agora audio/video calls (`lib/modules/chat`, `lib/modules/conversations`, `lib/modules/realtime`).
- **Stories, Events & Goals** — User stories, community events, goal tracking, and scheduled alarms (`lib/modules/events`, `lib/modules/goals`, `lib/core/alarm`).
- **Wellbeing & Profile** — Self-help library (videos, articles, audio), therapist chat via Agora Chat SDK, and profile management (`lib/modules/profile`).
- **Payments** — Stripe integration with Apple Pay and Google Pay (`lib/modules/payment`).

## Tech Stack

| Layer | Technologies |
| --- | --- |
| **Framework** | Flutter (Dart SDK `^3.6.1`) |
| **State Management** | `hooks_riverpod`, `riverpod_annotation`, `flutter_hooks` |
| **Navigation & UI** | `get` (`GetMaterialApp`), `flutter_screenutil`, `google_fonts`, `bot_toast`, `skeletonizer` |
| **Backend & Realtime** | Appwrite (`appwrite`), `dio`, `web_socket_channel` |
| **Firebase** | `firebase_core`, `firebase_messaging`, `firebase_crashlytics`, `firebase_analytics`, `firebase_remote_config` |
| **Audio / Video / Chat** | `agora_rtc_engine`, `agora_chat_sdk`, `just_audio`, `audio_waveforms`, `video_player` |
| **Payments** | `flutter_stripe`, `pay` |
| **Local Storage** | `hive_flutter`, `get_storage`, `shared_preferences` |
| **ML & Media** | `google_mlkit_face_detection`, `camera`, `image_picker`, `photo_manager` |

## Prerequisites

- **Flutter SDK** compatible with Dart `^3.6.1`
- **Xcode** (for iOS/macOS builds) and/or **Android Studio** (for Android builds)
- **CocoaPods** (for iOS)

## Quick Start

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Configure `config/app_config.json`:**
   Update the placeholder secret keys in `config/app_config.json` with your local credentials (see [Configuration Guide](docs/configuration.md)). Never commit live secret keys to git.

3. **Run the app:**
   ```bash
   flutter run
   ```
   > In non-release builds, `DevicePreview` is enabled automatically in `lib/main.dart`.

4. **Run static analysis and tests:**
   ```bash
   dart analyze
   flutter test
   ```

## Project Structure

```text
├── assets/                 # Images, SVGs, fonts/flags, audio, payment configs
├── config/
│   └── app_config.json     # Runtime config loaded by ConfigReader
├── docs/
│   ├── architecture.md     # App startup, state, routing, and module layout
│   ├── configuration.md    # Environment, Appwrite, Firebase, Stripe, and Agora setup
│   ├── realtime-and-chat.md # Appwrite Realtime, Agora RTC calls, and Agora Chat SDK
│   ├── payments-and-alarms.md # Stripe, Apple/Google Pay, and background alarms
│   └── routing-and-state.md # GetX routing, Branch deep linking, and Riverpod patterns
├── lib/
│   ├── config/             # Routing (app_router.dart, deep_link_service.dart) & themes
│   ├── core/               # Shared utilities, API/Appwrite client, alarm, location, widgets
│   ├── cores/              # Logger, local storage, remote config helpers
│   ├── model/              # Shared data models
│   ├── modules/            # Feature modules (auth, chat, events, goals, matches, payment, profile, realtime)
│   ├── res/                # Extensions & resource helpers
│   ├── services/           # API service wrappers
│   ├── firebase_init.dart  # AppInitializer (Firebase, Hive, FCM, Agora call setup)
│   ├── firebase_options.dart
│   ├── main.dart           # Entry point
│   └── swipe.dart          # Root GetMaterialApp & Riverpod listeners
└── test/                   # Unit and widget tests
```

## Documentation

- [Architecture Overview](docs/architecture.md)
- [Configuration & Services](docs/configuration.md)
- [Realtime, Chat & Calls](docs/realtime-and-chat.md)
- [Payments & Background Alarms](docs/payments-and-alarms.md)
- [Routing, Deep Linking & State Management](docs/routing-and-state.md)
