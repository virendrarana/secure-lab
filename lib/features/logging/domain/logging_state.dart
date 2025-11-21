class LoggingState {
  final List<String> naiveLogs;
  final List<String> secureLogs;
  final bool isBusy;
  final bool showDetails;

  const LoggingState({
    this.naiveLogs = const [],
    this.secureLogs = const [],
    this.isBusy = false,
    this.showDetails = true,
  });

  LoggingState copyWith({
    List<String>? naiveLogs,
    List<String>? secureLogs,
    bool? isBusy,
    bool? showDetails,
  }) {
    return LoggingState(
      naiveLogs: naiveLogs ?? this.naiveLogs,
      secureLogs: secureLogs ?? this.secureLogs,
      isBusy: isBusy ?? this.isBusy,
      showDetails: showDetails ?? this.showDetails,
    );
  }
}
