import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../authentication/domain/view_model/notifier/ui_handler.dart';
import '../../../../authentication/domain/view_model/notifier/ui_handler_impl.dart';

class HelpServiceNotifier extends StateNotifier {
  final UIHandler uiHandler;
  final Ref ref;
  HelpServiceNotifier(this.ref, this.uiHandler) : super(null);
}

final helpServiceProvider = StateNotifierProvider((ref) {
  final uiHandler = ref.read(authenticationUIHandlerProvider);
  return HelpServiceNotifier(
    ref,
    uiHandler,
  );
});
