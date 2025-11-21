import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/crypto_service.dart';
import 'encryption_state.dart';

/// PROVIDERS

// Model provider (CryptoService) – DI point, easy to mock in tests.
final cryptoServiceProvider = Provider<CryptoService>((ref) {
  return CryptoService();
});

// ViewModel provider – MVVM: View listens to this.
final encryptionViewModelProvider =
StateNotifierProvider<EncryptionViewModel, EncryptionState>((ref) {
  final cryptoService = ref.watch(cryptoServiceProvider);
  return EncryptionViewModel(cryptoService);
});

/// VIEWMODEL
///
/// - Knows how to call CryptoService.
/// - Knows how to update EncryptionState.
/// - Does NOT import Flutter UI classes.
class EncryptionViewModel extends StateNotifier<EncryptionState> {
  final CryptoService _cryptoService;

  EncryptionViewModel(this._cryptoService) : super(const EncryptionState());

  void setAlgorithm(EncryptionAlgorithm algo) {
    state = state.copyWith(selectedAlgo: algo, errorMessage: null);
  }

  void updatePlainText(String value) {
    state = state.copyWith(plainText: value, errorMessage: null);
  }

  void clear() {
    state = const EncryptionState();
  }

  // --- AES actions ---

  void encryptAes() {
    if (state.plainText.isEmpty) {
      state = state.copyWith(errorMessage: 'Enter some text to encrypt.');
      return;
    }
    try {
      final cipher = _cryptoService.encryptAes(state.plainText);
      state = state.copyWith(
        aesCipherText: cipher,
        aesDecryptedText: '',
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: 'AES encryption failed: $e');
    }
  }

  void decryptAes() {
    if (state.aesCipherText.isEmpty) {
      state = state.copyWith(errorMessage: 'No AES cipher text to decrypt.');
      return;
    }
    try {
      final decrypted = _cryptoService.decryptAes(state.aesCipherText);
      state = state.copyWith(
        aesDecryptedText: decrypted,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: 'AES decryption failed: $e');
    }
  }

  // --- RSA actions ---

  void generateRsaKeys() {
    state = state.copyWith(isBusy: true, errorMessage: null);
    try {
      final pair = _cryptoService.generateRsaKeyPair();
      state = state.copyWith(
        rsaPublicKey: pair.publicKey,
        rsaPrivateKey: pair.privateKey,
        rsaCipherText: '',
        rsaDecryptedText: '',
        isBusy: false,
      );
    } catch (e) {
      state = state.copyWith(
        isBusy: false,
        errorMessage: 'Failed to generate RSA keys: $e',
      );
    }
  }

  void encryptRsa() {
    if (state.plainText.isEmpty) {
      state = state.copyWith(errorMessage: 'Enter text to encrypt with RSA.');
      return;
    }
    if (state.rsaPublicKey == null) {
      state = state.copyWith(errorMessage: 'Generate RSA keys first.');
      return;
    }

    try {
      final cipher = _cryptoService.encryptRsa(state.plainText, state.rsaPublicKey!);
      state = state.copyWith(
        rsaCipherText: cipher,
        rsaDecryptedText: '',
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: 'RSA encryption failed: $e');
    }
  }

  void decryptRsa() {
    if (state.rsaCipherText.isEmpty) {
      state = state.copyWith(errorMessage: 'No RSA cipher text to decrypt.');
      return;
    }
    if (state.rsaPrivateKey == null) {
      state = state.copyWith(errorMessage: 'Generate RSA keys first.');
      return;
    }

    try {
      final decrypted =
      _cryptoService.decryptRsa(state.rsaCipherText, state.rsaPrivateKey!);
      state = state.copyWith(
        rsaDecryptedText: decrypted,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(errorMessage: 'RSA decryption failed: $e');
    }
  }
}
