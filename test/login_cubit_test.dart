import 'package:assignment/business_logic/cubit/login_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'mocks.mocks.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LoginCubit subject;
  late MockBiometricService mockAuthService;

  setUp(() {
    mockAuthService = MockBiometricService();
    subject = LoginCubit(mockAuthService);
  });

  tearDown(() {
    subject.close();
  });

  group('Login Cubit - Biometric Flow', () {
    test('Biometric login needs to succeed and set isSuccess: true', () async {
      when(mockAuthService.authenticate()).thenAnswer((_) async => true);

      await subject.loginWithBiometrics();
      final theFinalState = subject.state;

      expect(theFinalState.isSuccess, equals(true));
      expect(theFinalState.errorMessage, isNull);
    });

    test('Biometric login failure should emit the specific message', () async {
      when(mockAuthService.authenticate()).thenAnswer((_) async => false);

      await subject.loginWithBiometrics();
      final theFinalState = subject.state;

      expect(theFinalState.isSuccess, isFalse);
      expect(
        theFinalState.errorMessage,
        startsWith('Biometric authentication failed'),
      );
    });
  });
}
