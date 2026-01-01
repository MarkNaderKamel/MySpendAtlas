import 'package:local_auth/local_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isDeviceSupported() async {
    try {
      final bool canCheckBiometrics = await _auth.canCheckBiometrics;
      final bool isDeviceSupported = await _auth.isDeviceSupported();
      debugPrint('Biometrics: canCheck=$canCheckBiometrics, isSupported=$isDeviceSupported');
      return canCheckBiometrics || isDeviceSupported;
    } on PlatformException catch (e) {
      debugPrint('Biometric support check failed: $e');
      return false;
    }
  }

  /// Get available biometric types (fingerprint, face, etc.)
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      final List<BiometricType> availableBiometrics = await _auth.getAvailableBiometrics();
      debugPrint('Available biometrics: $availableBiometrics');
      return availableBiometrics;
    } on PlatformException catch (e) {
      debugPrint('Failed to get available biometrics: $e');
      return [];
    }
  }

  Future<bool> authenticate() async {
    try {
      // First check if device supports biometrics
      final isSupported = await isDeviceSupported();
      if (!isSupported) {
        debugPrint('Biometrics not supported on this device');
        return false;
      }

      // Get available biometrics for debugging
      final available = await getAvailableBiometrics();
      if (available.isEmpty) {
        debugPrint('No biometrics enrolled on this device');
        // Return true if no biometrics enrolled (allow access)
        return true;
      }

      final result = await _auth.authenticate(
        localizedReason: 'Please authenticate to access your finances',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false, // Allow PIN/Pattern fallback
          useErrorDialogs: true, // Show system error dialogs
          sensitiveTransaction: true,
        ),
      );
      debugPrint('Biometric authentication result: $result');
      return result;
    } on PlatformException catch (e) {
      debugPrint('Biometric Error: ${e.code} - ${e.message}');
      // If there's an error, allow access (fail-open for better UX)
      // User can still secure with biometrics when issue is resolved
      if (e.code == 'NotAvailable' || e.code == 'NotEnrolled') {
        return true; // Skip biometric if not available
      }
      return false;
    }
  }
}

final biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());

