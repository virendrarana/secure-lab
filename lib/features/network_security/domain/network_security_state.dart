enum NetworkMode {
  insecure,
  secure,
}

class NetworkSecurityState {
  final String userId;
  final String token;
  final NetworkMode mode;

  final String requestPreview;
  final String responsePreview;

  final bool isBusy;
  final bool showDetails;

  const NetworkSecurityState({
    this.userId = 'u_12345',
    this.token = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.ABCD1234',
    this.mode = NetworkMode.insecure,
    this.requestPreview = '',
    this.responsePreview = '',
    this.isBusy = false,
    this.showDetails = true,
  });

  NetworkSecurityState copyWith({
    String? userId,
    String? token,
    NetworkMode? mode,
    String? requestPreview,
    String? responsePreview,
    bool? isBusy,
    bool? showDetails,
  }) {
    return NetworkSecurityState(
      userId: userId ?? this.userId,
      token: token ?? this.token,
      mode: mode ?? this.mode,
      requestPreview: requestPreview ?? this.requestPreview,
      responsePreview: responsePreview ?? this.responsePreview,
      isBusy: isBusy ?? this.isBusy,
      showDetails: showDetails ?? this.showDetails,
    );
  }
}
