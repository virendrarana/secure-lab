/// Immutable UI state for the Secure Storage page.
///
/// ViewModel updates this, and UI rebuilds accordingly.
class StorageState {
  final String input;

  final String? insecureStored;
  final String? secureStored;

  final bool isBusy;
  final String? errorMessage;

  const StorageState({
    this.input = '',
    this.insecureStored,
    this.secureStored,
    this.isBusy = false,
    this.errorMessage,
  });

  StorageState copyWith({
    String? input,
    String? insecureStored,
    String? secureStored,
    bool? isBusy,
    String? errorMessage,
  }) {
    return StorageState(
      input: input ?? this.input,
      insecureStored: insecureStored ?? this.insecureStored,
      secureStored: secureStored ?? this.secureStored,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: errorMessage,
    );
  }
}
