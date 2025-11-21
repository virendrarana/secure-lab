import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/network_security/domain/network_security_service.dart';

import 'network_security_state.dart';

/// DI for service
final networkSecurityServiceProvider = Provider<NetworkSecurityService>((ref) {
  return NetworkSecurityService();
});

/// ViewModel provider
final networkSecurityViewModelProvider =
StateNotifierProvider<NetworkSecurityViewModel, NetworkSecurityState>((ref) {
  final service = ref.watch(networkSecurityServiceProvider);
  return NetworkSecurityViewModel(service);
});

class NetworkSecurityViewModel extends StateNotifier<NetworkSecurityState> {
  final NetworkSecurityService _service;

  NetworkSecurityViewModel(this._service)
      : super(const NetworkSecurityState());

  void updateUserId(String value) {
    state = state.copyWith(userId: value);
  }

  void updateToken(String value) {
    state = state.copyWith(token: value);
  }

  void setMode(NetworkMode mode) {
    state = state.copyWith(mode: mode);
  }

  void toggleDetails() {
    state = state.copyWith(showDetails: !state.showDetails);
  }

  Future<void> simulateRequest() async {
    state = state.copyWith(isBusy: true);

    await Future.delayed(const Duration(milliseconds: 300));

    final payload = _service.buildRequestPayload(userId: state.userId);
    final baseUrl =
    state.mode == NetworkMode.insecure ? 'http://api.example.com' : 'https://api.example.com';

    final request = state.mode == NetworkMode.insecure
        ? _service.buildInsecureRequest(
      baseUrl: baseUrl,
      token: state.token,
      payload: payload,
    )
        : _service.buildSecureRequest(
      baseUrl: baseUrl,
      token: state.token,
      payload: payload,
    );

    final response = _service.buildResponseLog();

    state = state.copyWith(
      requestPreview: request,
      responsePreview: response,
      isBusy: false,
    );
  }
}
