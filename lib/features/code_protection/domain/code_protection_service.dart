class CodeProtectionService {
  /// Simulated decompiled code BEFORE obfuscation.
  String get beforeObfuscationSnippet => '''
// Decompiled (simplified) – BEFORE obfuscation

class AuthRepository {
  final ApiClient apiClient;

  AuthRepository(this.apiClient);

  Future<String> login(String email, String password) async {
    final response = await apiClient.post(
      '/login',
      body: {'email': email, 'password': password},
    );
    return response.data['token'];
  }
}
''';

  /// Simulated decompiled code AFTER obfuscation.
  String get afterObfuscationSnippet => '''
// Decompiled (simplified) – AFTER obfuscation

class A {
  final B a;

  A(this.a);

  Future<String> b(String c, String d) async {
    final e = await a.f(
      '/g',
      h: {'i': c, 'j': d},
    );
    return e.k['l'];
  }
}
''';

  /// BAD example: hardcoding secrets directly in the Flutter app.
  String get badSecretsSnippet => '''
// ❌ BAD: Secrets hardcoded in client app

class PaymentConfig {
  // Real Stripe secret key should NEVER be in the app.
  static const stripeSecretKey = 'sk_live_51M6...REAL_SECRET...';

  // Calling Stripe directly from mobile app is also wrong.
  static const stripeBaseUrl = 'https://api.stripe.com/v1';
}
''';

  /// BETTER approach: no real secrets in the app, only public/config data.
  String get goodSecretsSnippet => '''
// ✅ BETTER: No real secrets in client

class PaymentConfig {
  // Public publishable key (ok to be in app, still treat with care).
  static const stripePublishableKey = 'pk_live_...';

  // App talks to YOUR backend, not directly to Stripe secret APIs.
  static const backendBaseUrl = 'https://api.your-backend.com';
}

// Example idea:
// 1. App -> your backend: "I want to create payment"
// 2. Backend (with secret key) talks to Stripe.
// 3. Backend returns a short-lived client secret/token to the app.
''';

  /// Command snippet to show in UI (for your slides / demo).
  String get obfuscationCommand => '''
flutter build appbundle \\
  --release \\
  --obfuscate \\
  --split-debug-info=build/debug-info
''';
}
