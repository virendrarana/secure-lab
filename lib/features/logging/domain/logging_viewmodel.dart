import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/logging/domain/logging_service.dart';

import 'logging_state.dart';

/// DI for the model
final loggingServiceProvider = Provider<LoggingService>((ref) {
  return LoggingService();
});

/// ViewModel provider (MVVM)
final loggingViewModelProvider =
StateNotifierProvider<LoggingViewModel, LoggingState>((ref) {
  final service = ref.watch(loggingServiceProvider);
  return LoggingViewModel(service);
});

/// VIEWMODEL – coordinates demo logic
class LoggingViewModel extends StateNotifier<LoggingState> {
  final LoggingService _service;

  LoggingViewModel(this._service) : super(const LoggingState());

  LoggingService get service => _service;

  Future<void> simulateApiCall() async {
    state = state.copyWith(isBusy: true);
    await Future.delayed(const Duration(milliseconds: 400)); // small delay for UX

    final resp = _service.simulateSensitiveResponse();
    final naive = _service.formatNaiveLog(resp);
    final secure = _service.formatSecureLog(resp);

    final updatedNaive = [...state.naiveLogs, naive];
    final updatedSecure = [...state.secureLogs, secure];

    state = state.copyWith(
      naiveLogs: updatedNaive,
      secureLogs: updatedSecure,
      isBusy: false,
    );
  }

  void clearLogs() {
    state = state.copyWith(
      naiveLogs: const [],
      secureLogs: const [],
    );
  }

  void toggleDetails() {
    state = state.copyWith(showDetails: !state.showDetails);
  }
}
