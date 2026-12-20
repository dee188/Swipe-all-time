// import 'package:flutter_test/flutter_test.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/core/widget/phone_number_formatter/intl_phone_number_input.dart';
// import 'package:swipe/modules/authentication/presentation/onboarding/riverpod/phone_verify.dart';
// import 'package:swipe/modules/authentication/presentation/onboarding/riverpod/phone_verify_can_proceed.dart';
//
// void main() {
//   group("Can proceed with phone verification", () {
//     late ProviderContainer container;
//     setUp(() {
//       container = ProviderContainer();
//     });
//
//     tearDown(() {
//       container.dispose();
//     });
//
//     test("check the initial State", () {
//       final canProceedNotifier = container.read(
//         canProceedProvider.notifier,
//       );
//       expect(canProceedNotifier.state, false);
//     });
//
//     test("checking the validate Logic when number is invalid", () async {
//       final canProceedNotifier = container.read(
//         canProceedProvider.notifier,
//       );
//       container.read(phoneVerificationProvider.notifier).updateNumberValidation(
//             true,
//             PhoneNumber(),
//           );
//       await canProceedNotifier.validate("Testing");
//       expect(
//         canProceedNotifier.state,
//         false,
//       );
//     });
//
//     test("checking the validate Logic when number is valid", () async {
//       final canProceedNotifier = container.read(
//         canProceedProvider.notifier,
//       );
//       container.read(phoneVerificationProvider.notifier).updateNumberValidation(
//             false,
//             PhoneNumber(),
//           );
//       await canProceedNotifier.validate("Testing");
//       expect(
//         canProceedNotifier.state,
//         true,
//       );
//     });
//   });
// }
