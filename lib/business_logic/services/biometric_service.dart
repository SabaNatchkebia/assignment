import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> authenticate() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) return false;

      final available = await _auth.getAvailableBiometrics();
      final isFace = available.contains(BiometricType.face);

      final result = await _auth.authenticate(
        localizedReason: isFace
            ? "Use Face ID to login"
            : "Use fingerprint to login",
        biometricOnly: true,
      );

      return result;
    } catch (e) {
      return false;
    }
  }
}
