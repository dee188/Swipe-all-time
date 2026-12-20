import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';

void main() {
  late final ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  test("checking the controller initial state", () {
    final textCtrlNotifier = container.read(textControllersProvider.notifier);

    expect(
      textCtrlNotifier.state.keys.length,
      0,
    );

    textCtrlNotifier.initializeTextController(["email"]);
    expect(
      textCtrlNotifier.state.keys.length,
      1,
    );

    textCtrlNotifier.getTextController("email");
    expect(
      textCtrlNotifier.state.keys.length,
      1,
    );

    textCtrlNotifier.getTextController(
      "password",
    );
    expect(textCtrlNotifier.state.keys.length, 2);

    bool isDone = textCtrlNotifier.removeController("email");
    expect(
      isDone,
      true,
    );
    expect(
      textCtrlNotifier.state.keys.length,
      1,
    );

    bool isDone2 = textCtrlNotifier.removeController("email");
    expect(
      isDone2,
      false,
    );
    expect(
      textCtrlNotifier.state.keys.length,
      1,
    );
  });
}
