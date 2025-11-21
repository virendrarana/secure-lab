import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/screen_security/domain/screen_security_service.dart';


import 'screen_security_state.dart';

/// DI for the service
final screenSecurityServiceProvider = Provider<ScreenSecurityService>((ref) {
  return ScreenSecurityService();
});

/// ViewModel provider
final screenSecurityViewModelProvider =
StateNotifierProvider<ScreenSecurityViewModel, ScreenSecurityState>((ref) {
  final service = ref.watch(screenSecurityServiceProvider);
  return ScreenSecurityViewModel(service);
});

/// VIEWMODEL – coordinates the secure-flag demo.
class ScreenSecurityViewModel extends StateNotifier<ScreenSecurityState> {
  final ScreenSecurityService _service;

  ScreenSecurityViewModel(this._service) : super(const ScreenSecurityState());

  Future<void> toggleProtection() async {
    state = state.copyWith(isBusy: true, message: null);

    try {
      if (state.isProtected) {
        await _service.disableSecureFlag();
        state = state.copyWith(
          isProtected: false,
          isBusy: false,
          message: Platform.isAndroid
              ? 'Screen protection disabled. Screenshots are allowed again.'
              : 'Screen protection flag disabled (no-op on this platform).',
        );
      } else {
        await _service.enableSecureFlag();
        state = state.copyWith(
          isProtected: true,
          isBusy: false,
          message: Platform.isAndroid
              ? 'Screen protection enabled. Try opening Recents or take a screenshot.'
              : 'On Android this would block screenshots and Recents preview.',
        );
      }
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        message: 'Failed to update screen security: $e',
      );
    }
  }
}
