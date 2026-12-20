# Architecture Overview

## Startup Flow

1. **`lib/main.dart` (`main`)**
   - Calls `WidgetsFlutterBinding.ensureInitialized()`.
   - Loads `config/app_config.json` via `ConfigReader.initialize()`.
   - Runs `AppInitializer.initialize()` (defined in `lib/firebase_init.dart`) and `configureFirebaseForIsolate()`.
   - Configures Stripe (`Stripe.publishableKey`, `Stripe.merchantIdentifier = "merchant.com.jidnations.swipe"`, `Stripe.instance.applySettings()`).
   - Wraps the app in `DevicePreview` (enabled when `!kReleaseMode`) and `SwipeWrapper`.

2. **`SwipeWrapper` & `Swipe` (`lib/main.dart`, `lib/swipe.dart`)**
   - `SwipeWrapper` provides a root `ProviderScope` with a `UniqueKey` (allowing full app state reset via `SwipeWrapper.restartApp(context)`), initializes `AppWriteRealtimeController.init(ref)`, and dismisses the keyboard on background tap.
   - `Swipe` initializes `ScreenUtilInit` (`designSize: Size(430, 932)`) and `GetMaterialApp`:
     - **Theme:** `MyAppThemes.lightTheme` / `MyAppThemes.darkTheme` controlled by `appThemeProvider`.
     - **Routing:** `appRouters()` with `Routes.splashScreen` as `initialRoute` and `Nav.key` as `navigatorKey`.
     - **Global Listeners:** Listens to `realtimeLoadingProvider` (showing/hiding `BotToast` loading overlays) and `appWriteNotifierProvider` (subscribing/unsubscribing `AppWriteRealtimeController` on session changes).

3. **`AppInitializer` (`lib/firebase_init.dart`)**
   - Bootstraps Firebase Core, Crashlytics, Remote Config, Hive local storage, FCM & `flutter_local_notifications`, alarms (`alarm`), Branch deep linking (`flutter_branch_sdk`), and incoming Agora call handling.

## Directory Layout

### `lib/core/`
Cross-cutting infrastructure shared across feature modules:
- `alarm/` — Alarm scheduling and ringing screen (`alarm_provider.dart`).
- `animations/` — Reusable animation helpers.
- `api_handler/` — Appwrite service (`appwrite_service.dart`), REST client config (`api_client_config.dart`), endpoints (`endpoints.dart`), WebSocket handler, and `ApiConstants`.
- `audio_handler/`, `file_handler/`, `image_handler/`, `video_handler/` — Media playback, compression, caching, and file handling.
- `liveliness/` — Face scan / liveness verification.
- `local_data/`, `location/`, `navigation/`, `network/`, `error/`, `utils/`, `widget/` — Core helpers and shared UI components.

### `lib/modules/`
Feature-oriented modules (typically split into `data/`, `domain/`, `models/`, `presentation/` or `views/`, and `view_model/`):
- `authentication/` — Sign up, sign in, phone verification, onboarding.
- `chat/` — Messaging, audio bubbles, and Agora audio/video call screens.
- `conversations/` — Conversation list and inbox state.
- `dashboard_box/` — Dashboard container / shell.
- `events/` — Events feed and details.
- `goals/` — Goal creation and tracking.
- `home/` — Main swipe/discovery experience.
- `matches/` — Match management.
- `payment/` — Stripe, Apple Pay, and Google Pay checkout flows.
- `profile/` — User profile, settings, and `wellbeing/` (self-help library & therapist chat).
- `realtime/` — Appwrite realtime subscriptions for matches, presence, stories, and swipes.

## Testing

Tests live in `test/`:
- `can_verify_phone_test.dart`
- `dio_consumer_test.dart`
- `location_service_test.dart`
- `phone_verification_test.dart`
- `text_controllers_provider_test.dart`
- `widget_test.dart`

Run all tests with:
```bash
flutter test
```
