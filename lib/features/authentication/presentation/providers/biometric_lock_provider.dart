import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suken_beje/config/localization/locale_provider.dart';
import 'package:suken_beje/features/authentication/data/services/biometric_lock_service.dart';

class BiometricLockState extends Equatable {
  const BiometricLockState({
    this.isSupported = false,
    this.isEnabled = false,
    this.isUnlocked = true,
    this.isAuthenticating = false,
    this.errorMessage,
  });

  final bool isSupported;
  final bool isEnabled;
  final bool isUnlocked;
  final bool isAuthenticating;
  final String? errorMessage;

  bool get shouldShowLock => isSupported && isEnabled && !isUnlocked;

  BiometricLockState copyWith({
    bool? isSupported,
    bool? isEnabled,
    bool? isUnlocked,
    bool? isAuthenticating,
    String? errorMessage,
    bool clearError = false,
  }) {
    return BiometricLockState(
      isSupported: isSupported ?? this.isSupported,
      isEnabled: isEnabled ?? this.isEnabled,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isSupported,
        isEnabled,
        isUnlocked,
        isAuthenticating,
        errorMessage,
      ];
}

final biometricLockServiceProvider = Provider<BiometricLockService>((ref) {
  return BiometricLockService();
});

final biometricLockProvider =
    StateNotifierProvider<BiometricLockController, BiometricLockState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final service = ref.watch(biometricLockServiceProvider);
  return BiometricLockController(prefs: prefs, service: service)..init();
});

class BiometricLockController extends StateNotifier<BiometricLockState> {
  BiometricLockController({
    required SharedPreferences prefs,
    required BiometricLockService service,
  })  : _prefs = prefs,
        _service = service,
        super(
          BiometricLockState(
            isEnabled: prefs.getBool(storageKey) ?? false,
            isUnlocked: !(prefs.getBool(storageKey) ?? false),
          ),
        );

  static const String storageKey = 'suken_beje_biometric_lock_enabled_v1';

  final SharedPreferences _prefs;
  final BiometricLockService _service;

  Future<void> init() async {
    final supported = await _service.isSupported();
    if (!mounted) return;
    if (!supported) {
      state = state.copyWith(isSupported: false, isUnlocked: true);
    } else {
      state = state.copyWith(
        isSupported: true,
        isUnlocked: !state.isEnabled,
      );
    }
  }

  Future<bool> setEnabled(bool enabled) async {
    if (!state.isSupported) return false;
    if (enabled) {
      final verified = await _service.authenticate(
        reason: 'Verify fingerprint or face to enable app lock',
      );
      if (!verified) return false;
    }
    await _prefs.setBool(storageKey, enabled);
    state = state.copyWith(
      isEnabled: enabled,
      isUnlocked: true,
      clearError: true,
    );
    return true;
  }

  void lockIfEnabled() {
    if (state.isSupported && state.isEnabled && state.isUnlocked) {
      state = state.copyWith(isUnlocked: false, clearError: true);
    }
  }

  Future<bool> lockForAppExit() async {
    if (!state.isSupported) await init();
    if (!state.isSupported) return false;
    await _prefs.setBool(storageKey, true);
    state = state.copyWith(
      isEnabled: true,
      isUnlocked: false,
      clearError: true,
    );
    return true;
  }

  /// Marks the current session unlocked right after a fresh login so the user
  /// isn't immediately prompted again on the same login action.
  void markUnlockedForSession() {
    if (!state.isUnlocked) {
      state = state.copyWith(isUnlocked: true, clearError: true);
    }
  }

  Future<bool> unlock() async {
    if (state.isAuthenticating) return false;
    state = state.copyWith(isAuthenticating: true, clearError: true);
    final ok = await _service.authenticate();
    if (!mounted) return ok;
    state = state.copyWith(
      isAuthenticating: false,
      isUnlocked: ok,
      errorMessage: ok ? null : 'Verification failed. Tap to try again.',
    );
    return ok;
  }
}
