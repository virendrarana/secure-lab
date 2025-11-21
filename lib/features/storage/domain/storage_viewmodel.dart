import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/storage/domain/storage_service.dart';

import 'storage_state.dart';

/// DI for StorageService (MODEL)
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

/// ViewModel provider (MVVM)
final storageViewModelProvider =
StateNotifierProvider<StorageViewModel, StorageState>((ref) {
  final service = ref.watch(storageServiceProvider);
  return StorageViewModel(service); // ❌ no .loadInitial() here
});

/// VIEWMODEL (holds logic, talks to StorageService)
class StorageViewModel extends StateNotifier<StorageState> {
  final StorageService _service;

  StorageViewModel(this._service) : super(const StorageState());

  // Called once on creation.
  Future<void> loadInitial() async {
    state = state.copyWith(isBusy: true, errorMessage: null);
    try {
      final insecure = await _service.readInsecure();
      final secure = await _service.readSecure();
      state = state.copyWith(
        insecureStored: insecure,
        secureStored: secure,
        isBusy: false,
      );
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Failed to load initial values: $e',
      );
    }
  }

  void updateInput(String value) {
    state = state.copyWith(input: value, errorMessage: null);
  }

  Future<void> saveInsecure() async {
    if (state.input.isEmpty) {
      state = state.copyWith(errorMessage: 'Enter a value to store.');
      return;
    }
    state = state.copyWith(isBusy: true, errorMessage: null);
    try {
      await _service.saveInsecure(state.input);
      final insecure = await _service.readInsecure();
      state = state.copyWith(
        insecureStored: insecure,
        isBusy: false,
      );
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Failed to save insecurely: $e',
      );
    }
  }

  Future<void> clearInsecure() async {
    state = state.copyWith(isBusy: true, errorMessage: null);
    try {
      await _service.clearInsecure();
      state = state.copyWith(
        insecureStored: null,
        isBusy: false,
      );
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Failed to clear insecure value: $e',
      );
    }
  }

  Future<void> saveSecure() async {
    if (state.input.isEmpty) {
      state = state.copyWith(errorMessage: 'Enter a value to store securely.');
      return;
    }
    state = state.copyWith(isBusy: true, errorMessage: null);
    try {
      await _service.saveSecure(state.input);
      final secure = await _service.readSecure();
      state = state.copyWith(
        secureStored: secure,
        isBusy: false,
      );
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Failed to save securely: $e',
      );
    }
  }

  Future<void> clearSecure() async {
    state = state.copyWith(isBusy: true, errorMessage: null);
    try {
      await _service.clearSecure();
      state = state.copyWith(
        secureStored: null,
        isBusy: false,
      );
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Failed to clear secure value: $e',
      );
    }
  }
}
