class LoggingService {
  /// Simulate a backend response that includes sensitive data.
  Map<String, dynamic> simulateSensitiveResponse() {
    return {
      'userId': 'u_12345',
      'email': 'alice.secure@example.com',
      'accessToken': 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.ABCD1234',
      'cardLast4': '4242',
      'ipAddress': '192.168.0.42',
      'device': 'Pixel 7 Pro',
    };
  }

  /// ❌ Naive logging: dump the entire response as-is.
  String formatNaiveLog(Map<String, dynamic> resp) {
    return 'Naive log -> $resp';
  }

  /// ✅ Secure logging: mask or remove sensitive fields.
  String formatSecureLog(Map<String, dynamic> resp) {
    final maskedEmail = _maskEmail(resp['email'] as String?);
    final maskedToken = _maskToken(resp['accessToken'] as String?);
    final maskedCard = _maskCard(resp['cardLast4'] as String?);

    return 'Secure log -> { '
        'userId: ${resp['userId']}, '
        'email: $maskedEmail, '
        'accessToken: $maskedToken, '
        'cardLast4: $maskedCard, '
        'device: ${resp['device']} '
        '}';
  }

  String _maskEmail(String? email) {
    if (email == null || !email.contains('@')) return '***@***';
    final parts = email.split('@');
    final name = parts[0];
    final domain = parts[1];
    final visible = name.length <= 2 ? name[0] : name.substring(0, 2);
    return '$visible***@$domain';
  }

  String _maskToken(String? token) {
    if (token == null || token.length < 6) return '***';
    final start = token.substring(0, 3);
    final end = token.substring(token.length - 3);
    return '$start***$end';
  }

  String _maskCard(String? last4) {
    if (last4 == null || last4.length != 4) return '****';
    return '**** **** **** $last4';
  }
}
