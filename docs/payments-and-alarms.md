# Payments & Background Alarms Deep Dive

## 1. Payments (`lib/modules/payment/`)

### Initialization (`lib/main.dart`)
At app startup, `main()` reads `stripe_live` from `ConfigReader` and configures `flutter_stripe`:
- `Stripe.publishableKey = publishableKey!`
- `Stripe.merchantIdentifier = "merchant.com.jidnations.swipe"`
- `await Stripe.instance.applySettings()`

### ViewModel & State (`lib/modules/payment/domain/payment_vm/payment_view_model.dart`)
`paymentViewModelProvider` (`NotifierProvider<PaymentViewModel, PaymentViewState>`) coordinates:
- `PaymentRepositoryImpl` (`paymentRepoProvider`) for backend payment/wallet calls (e.g., `getWallet()`).
- Native payment flows via `flutter_stripe` and `pay` (`assets/gpay.json`, `assets/applepay.json`).
- Analytics tracking via `AppAnalytics.logEvent(...)` and user feedback via `ToastNotification` / `HelperFunctions.openBottomSheetLoader(...)`.

---

## 2. Background Alarms (`lib/core/alarm/alarm_provider.dart`)

Alarm scheduling and ringing are managed by `AlarmNotifier` (`StateNotifier<AlarmState>`), built on the `alarm` package:

### Initialization (`AlarmNotifier.init()`)
1. Requests notification and Android exact-alarm permissions (`AlarmPermissions.checkNotificationPermission()`, `AlarmPermissions.checkAndroidScheduleExactAlarmPermission()`).
2. Calls `await Alarm.init()` (required for background execution) and initializes `AlarmNotificationHandler`.
3. Loads existing scheduled alarms sorted by `dateTime` (`loadAlarms()`).
4. Subscribes to two streams:
   - `Alarm.ringing` → `onAlarmTriggered(alarmSet)`
   - `Alarm.scheduled` → refreshes `state.alarms` via `loadAlarms()`

### Ringing Navigation
When an alarm fires in `onAlarmTriggered(AlarmSet set)`:
- Delays `300ms` so Flutter's navigator key (`Nav.nav`) is attached if waking from the background.
- Pushes `AppAlarmRingingScreen(alarmSettings: triggered)` onto `Nav.nav`.

### Default Alarm Settings (`initNewAlarm()`)
- Default time: `DateTime.now().add(Duration(minutes: 1))` with `second: 0`
- `loopAudio: true`, `vibrate: true`, `volume: 1.0`, `staircaseFade: false`
- Default sound: `'assets/sound/marimba.mp3'`
