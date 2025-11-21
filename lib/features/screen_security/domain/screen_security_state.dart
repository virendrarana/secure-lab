class ScreenSecurityState {
  final bool isProtected;
  final bool isBusy;
  final String? message;

  const ScreenSecurityState({
    this.isProtected = false,
    this.isBusy = false,
    this.message,
  });

  ScreenSecurityState copyWith({
    bool? isProtected,
    bool? isBusy,
    String? message,
  }) {
    return ScreenSecurityState(
      isProtected: isProtected ?? this.isProtected,
      isBusy: isBusy ?? this.isBusy,
      message: message,
    );
  }
}
