import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/app_lock/domain/app_lock_service.dart';


import 'app_lock_state.dart';

/// DI for service
final appLockServiceProvider = Provider<AppLockService>((ref) {
  return AppLockService();
});

/// ViewModel provider
final appLockViewModelProvider =
StateNotifierProvider<AppLockViewModel, AppLockState>((ref) {
  final service = ref.watch(appLockServiceProvider);
  return AppLockViewModel(service);
});

class AppLockViewModel extends StateNotifier<AppLockState> {
  final AppLockService _service;

  AppLockViewModel(this._service) : super(const AppLockState()) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isBusy: true);
    final canCheck = await _service.canCheckBiometrics();
    state = state.copyWith(
      canCheckBiometrics: canCheck,
      isBusy: false,
      message: canCheck
          ? 'This device supports biometric or device credential auth.'
          : 'Biometrics/device auth not available on this platform/emulator.',
    );
  }

  Future<void> authenticate() async {
    state = state.copyWith(isBusy: true, message: null);
    final ok = await _service.authenticate();
    state = state.copyWith(
      isUnlocked: ok,
      isBusy: false,
      message: ok
          ? 'Unlocked! Sensitive content is now visible.'
          : 'Authentication failed or cancelled.',
    );
  }

  void lock() {
    state = state.copyWith(
      isUnlocked: false,
      message: 'Locked again. Re-authenticate to view sensitive info.',
    );
  }
}
