import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/code_protection/domain/code_protection_service.dart';

import 'code_protection_state.dart';

/// DI for the model
final codeProtectionServiceProvider = Provider<CodeProtectionService>((ref) {
  return CodeProtectionService();
});

/// ViewModel provider
final codeProtectionViewModelProvider = StateNotifierProvider<
    CodeProtectionViewModel, CodeProtectionState>((ref) {
  final service = ref.watch(codeProtectionServiceProvider);
  return CodeProtectionViewModel(service);
});

/// VIEWMODEL (no Flutter UI imports here)
class CodeProtectionViewModel extends StateNotifier<CodeProtectionState> {
  final CodeProtectionService _service;

  CodeProtectionViewModel(this._service)
      : super(const CodeProtectionState());

  CodeProtectionService get service => _service;

  void setTab(CodeProtectionTab tab) {
    state = state.copyWith(selectedTab: tab);
  }

  void toggleDetails() {
    state = state.copyWith(showDetails: !state.showDetails);
  }
}
