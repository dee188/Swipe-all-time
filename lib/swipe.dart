import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/config/theme/theme_provider.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/navigation/nav.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_state/app_write_state.dart';
import 'package:swipe/modules/authentication/views/components/unknow_route_page.dart';
import 'package:swipe/modules/realtime/notifiers/realtime_controller.dart';

class Swipe extends ConsumerWidget {
  const Swipe({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Constants.context = context;
    Constants.genRef = ref;

    ref.listen<bool>(realtimeLoadingProvider, (prev, next) {
      if (next) {
        BotToast.showCustomLoading(
          toastBuilder: (_) => const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
          backgroundColor: Colors.black54,
        );
      } else {
        BotToast.closeAllLoading();
      }
    });

    ref.listen<AppWriteState>(appWriteNotifierProvider, (prev, next) {
      if (next.session != null) {
        // User logged in
        AppWriteRealtimeController.init(ref);
      } else {
        // User logged out
        AppWriteRealtimeController.unsubscribe();
      }
    });
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      minTextAdapt: true,
      builder: (context, child) {
        final botToastBuilder = BotToastInit();

        return GetMaterialApp(
          title: 'Swipe',
          navigatorKey: Nav.key,
          navigatorObservers: [
            RouteObserver(),
            BotToastNavigatorObserver(),
          ],
          debugShowCheckedModeBanner: false,
          theme: MyAppThemes.lightTheme,
          darkTheme: MyAppThemes.darkTheme,
          themeMode: ref.watch(appThemeProvider),
          getPages: appRouters(),
          initialRoute: Routes.splashScreen,

          builder: (context, child) {
            child = botToastBuilder(context, child);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: const TextScaler.linear(1.0),
              ),
              child: child,
            );
          },
          routingCallback: (routing) {
            log.d("Routing to: ${routing?.current}");
          },
          // Add these properties:
          unknownRoute: GetPage(
            name: '/notfound',
            page: () => UnknownRoutePage(),
          ),
          defaultTransition: Transition.fadeIn,
        );
      },
    );
  }
}
