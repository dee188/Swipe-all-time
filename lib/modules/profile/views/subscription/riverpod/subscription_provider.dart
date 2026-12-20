import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';

final subscriptionProvider = StateNotifierProvider((ref) {
  final uiHandler = ref.read(authenticationUIHandlerProvider);
  return SubscriptionNotifier(uiHandler);
});

class SubscriptionNotifier extends StateNotifier {
  final UIHandler uiHandler;
  SubscriptionNotifier(this.uiHandler) : super(null);

  void subscribe() {
    uiHandler.goBack();
    // uiHandler.showLoading();
    // Perform your subscription logic here
    //...
    // uiHandler.hideLoading();
    uiHandler.showSuccessSubscriptionBox();
  }

  void boostMyProfile() {
    uiHandler.goBack();
    // uiHandler.showLoading();
    // Perform your subscription logic here
    //...
    // uiHandler.hideLoading();
    uiHandler.showSuccessProfileBoostingBox();
  }

  void openCancelSubscriptionSheet() {
    uiHandler.showCancelSubscriptionSheet();
  }
}
