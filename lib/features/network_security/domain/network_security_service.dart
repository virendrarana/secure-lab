class NetworkSecurityService {
  /// Simulated API payload (e.g., login or profile fetch).
  Map<String, dynamic> buildRequestPayload({
    required String userId,
  }) {
    return {
      'userId': userId,
      'device': 'Pixel 7 Pro',
      'appVersion': '1.0.0',
    };
  }

  /// Simulate an "insecure" request with token in URL query.
  String buildInsecureRequest({
    required String baseUrl,
    required String token,
    required Map<String, dynamic> payload,
  }) {
    final url = '$baseUrl/profile?token=$token&userId=${payload['userId']}';

    return '''
// ❌ Insecure: token in URL + HTTP

REQUEST
  METHOD: GET
  URL: $url
  HEADERS:
    User-Agent: SecureLab/1.0.0
  BODY:
    (empty)

// Why bad?
// • URL may be logged in proxies, server logs, analytics.
// • Token can appear in browser history, referrer headers, etc.
''';
  }

  /// Simulate a "better" request with token in Authorization header and HTTPS.
  String buildSecureRequest({
    required String baseUrl,
    required String token,
    required Map<String, dynamic> payload,
  }) {
    final url = '$baseUrl/profile';

    return '''
// ✅ Better: HTTPS + token in Authorization header

REQUEST
  METHOD: POST
  URL: $url
  HEADERS:
    Authorization: Bearer $token
    Content-Type: application/json
    User-Agent: SecureLab/1.0.0
  BODY:
    ${_prettyJson(payload)}

// Why better?
// • Token is in header, not URL.
// • HTTPS protects data in transit (TLS).
// • Easier to redact sensitive headers in logs.
''';
  }

  /// Simulated response with sensitive fields.
  String buildResponseLog() {
    return '''
RESPONSE 200 OK
  HEADERS:
    Content-Type: application/json
  BODY:
    {
      "userId": "u_12345",
      "email": "alice.secure@example.com",
      "plan": "premium",
      "lastLoginIp": "192.168.0.42"
    }
''';
  }

  /// Certificate pinning example snippet for the UI (theory only).
  String get pinningSnippet => '''
// Dart IO example (conceptual)
// You don't need to run this in the demo; just show it.

import 'dart:io';
import 'package:flutter/services.dart' show rootBundle;

Future<HttpClient> createPinnedClient() async {
  final context = SecurityContext(withTrustedRoots: false);

  // 1. Load your server certificate (or public key) from assets
  final certData = await rootBundle.load('assets/certs/server.pem');
  context.setTrustedCertificatesBytes(certData.buffer.asUint8List());

  // 2. Create HttpClient that trusts only this certificate
  final client = HttpClient(context: context);

  // 3. Optional: extra check on server certificate
  client.badCertificateCallback = (cert, host, port) {
    // Return true only if cert matches expected fingerprint/subject/etc.
    return false;
  };

  return client;
}
''';

  String _prettyJson(Map<String, dynamic> map) {
    // Simple pretty-print; no external package needed.
    final buffer = StringBuffer('{\n');
    map.forEach((key, value) {
      buffer.writeln('  "$key": "$value",');
    });
    buffer.write('}');
    return buffer.toString();
  }
}
