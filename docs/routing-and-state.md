# Routing, Deep Linking & State Management Deep Dive

## 1. Navigation & Routing (`lib/config/route/`, `lib/core/navigation/nav.dart`)

The app uses `GetMaterialApp` (from `get`) configured in `lib/swipe.dart`:
- **`Nav.key` (`GlobalKey<NavigatorState>`)** — Exposed as `Nav.nav` (`NavigatorState?`) and `Nav.ctx` (`BuildContext?`) for navigation outside widget `BuildContext` (for example, background alarm triggers in `AlarmNotifier`).
- **`Routes` & `appRouters()` (`lib/config/route/app_router.dart`)** — Central route table using `GetPage` definitions, starting at `Routes.splashScreen` with `Transition.fadeIn` and `UnknownRoutePage` for `/notfound`.
- **Observers & Callbacks:** Uses `RouteObserver()` and `BotToastNavigatorObserver()`, and logs route transitions via `routingCallback`.
- **Screen Scaling:** `ScreenUtilInit` (`designSize: Size(430, 932)`, `minTextAdapt: true`) and a fixed `TextScaler.linear(1.0)` in `MediaQuery`.

---

## 2. Deep Linking (`lib/config/route/deep_link_service.dart`)

`DeepLinkingHandler` integrates `flutter_branch_sdk`:
- `DeepLinkingHandler.init()` subscribes to `FlutterBranchSdk.listSession()`.
- Guards against duplicate handling per app launch with `_handledThisLaunch`.
- When `+clicked_branch_link == true`, parses link metadata (`DeepLinkRequestModel`) and routes to the target screen.

---

## 3. State Management Patterns (`lib/main.dart`, `lib/swipe.dart`)

- **Root Scope & App Reset:** `SwipeWrapper` wraps the app in a `ProviderScope` keyed by `UniqueKey()`. Calling `SwipeWrapper.restartApp(context)` regenerates the key to cleanly reset all Riverpod providers.
- **Global Reactive Listeners (`Swipe.build`):**
  - `ref.listen<bool>(realtimeLoadingProvider, ...)` toggles the `BotToast` loading overlay.
  - `ref.listen<AppWriteState>(appWriteNotifierProvider, ...)` automatically connects or disconnects `AppWriteRealtimeController` when the user's session changes.
- **Feature ViewModels:** Modules use `NotifierProvider` (e.g., `paymentViewModelProvider`), `StateNotifierProvider` (e.g., `agoraProvider`), and `ConsumerStatefulWidget` / `HookConsumerWidget` in views.
