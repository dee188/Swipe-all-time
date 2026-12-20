// import 'package:flutter_test/flutter_test.dart';
// import 'package:mockito/mockito.dart';
// import 'package:riverpod/riverpod.dart';
// import 'package:swipe/core/widget/phone_number_formatter/src/utils/phone_number.dart';
// import 'package:swipe/modules/authentication/domain/entity/authentication_entity_exporter.dart';
// import 'package:swipe/modules/authentication/presentation/onboarding/riverpod/phone_verify.dart';
// import 'package:swipe/modules/authentication/presentation/shared/riverpod/ui_handler_impl.dart';
//
// import 'location_service_test.mocks.dart';
//
void main() {
//   group('PhoneVerificationNotifier Tests', () {
//     late ProviderContainer container;
//     late PhoneVerifyState initialStateValue;
//     late PhoneNumber updatedInfo;
//
//     setUp(() {
//       // Create a fresh provider container before each test
//       final mockAuthUIHandler = MockAuthenticationUIHandler();
//       when(() => mockAuthUIHandler.validatePassword("value")).thenReturn(() => "");
//
//       container = ProviderContainer(
//         overrides: [
//           authenticationUIHandlerProvider.overrideWithValue(mockAuthUIHandler),
//         ],
//       );
//       initialStateValue = PhoneVerifyState(
//         isNumberVerified: true,
//         phoneInfo: null,
//         passwordValid: null,
//       );
//       updatedInfo = PhoneNumber(
//         phoneNumber: "123",
//         dialCode: "+1",
//         isoCode: "(123) 456-7890",
//       );
//     });
//
//     tearDown(() {
//       // Dispose the provider container after each test
//       container.dispose();
//     });
//
//     test('Initial state is true', () {
//       // Access the provider
//       final initialState = container.read(phoneVerificationProvider);
//
//       // Assert that the initial state is true
//       expect(
//         initialState.isNumberVerified,
//         initialStateValue.isNumberVerified,
//       );
//
//       expect(
//         initialState.phoneInfo?.phoneNumber,
//         initialStateValue.phoneInfo?.phoneNumber,
//       );
//     });
//
//     test('updateNumberValidation updates state correctly', () {
//       // Access the notifier
//       final notifier = container.read(phoneVerificationProvider.notifier);
//
//       // Assert initial state
//       expect(
//         notifier.state.isNumberVerified,
//         initialStateValue.isNumberVerified,
//       );
//       expect(
//         notifier.state.phoneInfo?.phoneNumber,
//         initialStateValue.phoneInfo?.phoneNumber,
//       );
//
//       // Simulate an error (number invalid)
//       notifier.updateNumberValidation(
//         true,
//         updatedInfo,
//       );
//
//       // Assert state is updated to false
//       expect(
//         notifier.state.isNumberVerified,
//         false,
//       );
//
//       // Simulate no error (number valid)
//       notifier.updateNumberValidation(
//         false,
//         updatedInfo,
//       );
//
//       // Assert state is updated to true
//       expect(
//         notifier.state.isNumberVerified,
//         true,
//       );
//       expect(
//         notifier.state.phoneInfo?.phoneNumber,
//         updatedInfo.phoneNumber,
//       );
//
//       //password validity checker
//       notifier.validatePassword("Ade");
//
//       expect(
//         notifier.state.passwordValid?.isNotEmpty,
//         true,
//       );
//       notifier.validatePassword("Adeola");
//
//       expect(
//         notifier.state.passwordValid?.isNotEmpty,
//         true,
//       );
//       notifier.validatePassword("Adeola1");
//
//       expect(
//         notifier.state.passwordValid?.isNotEmpty,
//         true,
//       );
//       notifier.validatePassword("Adeola1#");
//
//       expect(
//         notifier.state.passwordValid?.isNotEmpty,
//         false,
//       );
//     });
//   });
}
