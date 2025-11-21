class AppLockState {
  final bool canCheckBiometrics;
  final bool isUnlocked;
  final bool isBusy;
  final String? message;

  const AppLockState({
    this.canCheckBiometrics = false,
    this.isUnlocked = false,
    this.isBusy = false,
    this.message,
  });

  AppLockState copyWith({
    bool? canCheckBiometrics,
    bool? isUnlocked,
    bool? isBusy,
    String? message,
  }) {
    return AppLockState(
      canCheckBiometrics: canCheckBiometrics ?? this.canCheckBiometrics,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isBusy: isBusy ?? this.isBusy,
      message: message,
    );
  }
}
