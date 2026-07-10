import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/providers/auth_providers.dart';

const _kPin = 'lock_pin';
const _kBiometrics = 'lock_biometrics';

// ── Configuração persistida ───────────────────────────────────────────────────

class LockConfig {
  final String? pin;
  final bool biometricsEnabled;

  const LockConfig({this.pin, this.biometricsEnabled = false});

  bool get hasPin => pin != null && pin!.isNotEmpty;
}

final lockConfigProvider = NotifierProvider<LockConfigNotifier, LockConfig>(
  LockConfigNotifier.new,
);

class LockConfigNotifier extends Notifier<LockConfig> {
  @override
  LockConfig build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return LockConfig(
      pin: prefs.getString(_kPin),
      biometricsEnabled: prefs.getBool(_kBiometrics) ?? false,
    );
  }

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  Future<void> setPin(String pin) async {
    await _prefs.setString(_kPin, pin);
    state = LockConfig(pin: pin, biometricsEnabled: state.biometricsEnabled);
  }

  Future<void> clearPin() async {
    await _prefs.remove(_kPin);
    await _prefs.remove(_kBiometrics);
    state = const LockConfig();
  }

  Future<void> setBiometrics(bool value) async {
    await _prefs.setBool(_kBiometrics, value);
    state = LockConfig(pin: state.pin, biometricsEnabled: value);
  }

  bool verifyPin(String entered) => entered == state.pin;
}

// ── Serviço de biometria ──────────────────────────────────────────────────────

final biometricServiceProvider = Provider<BiometricService>((ref) {
  return BiometricService();
});

class BiometricService {
  final _auth = LocalAuthentication();

  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) return false;
      final biometrics = await _auth.getAvailableBiometrics();
      return biometrics.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Desbloquear configurações do PIPA',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
