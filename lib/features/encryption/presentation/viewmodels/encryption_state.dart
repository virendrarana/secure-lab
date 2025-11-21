import 'package:pointycastle/export.dart' as pc;

enum EncryptionAlgorithm {
  aes,
  rsa,
}

/// Immutable state for EncryptionPage.
///
/// This is what the VIEW listens to.
/// ViewModel will update this state.
class EncryptionState {
  final EncryptionAlgorithm selectedAlgo;

  // Shared input
  final String plainText;

  // AES
  final String aesCipherText;
  final String aesDecryptedText;

  // RSA
  final String rsaCipherText;
  final String rsaDecryptedText;
  final pc.RSAPublicKey? rsaPublicKey;
  final pc.RSAPrivateKey? rsaPrivateKey;

  // UI helpers
  final bool isBusy;
  final String? errorMessage;

  const EncryptionState({
    this.selectedAlgo = EncryptionAlgorithm.aes,
    this.plainText = '',
    this.aesCipherText = '',
    this.aesDecryptedText = '',
    this.rsaCipherText = '',
    this.rsaDecryptedText = '',
    this.rsaPublicKey,
    this.rsaPrivateKey,
    this.isBusy = false,
    this.errorMessage,
  });

  EncryptionState copyWith({
    EncryptionAlgorithm? selectedAlgo,
    String? plainText,
    String? aesCipherText,
    String? aesDecryptedText,
    String? rsaCipherText,
    String? rsaDecryptedText,
    pc.RSAPublicKey? rsaPublicKey,
    pc.RSAPrivateKey? rsaPrivateKey,
    bool? isBusy,
    String? errorMessage,
  }) {
    return EncryptionState(
      selectedAlgo: selectedAlgo ?? this.selectedAlgo,
      plainText: plainText ?? this.plainText,
      aesCipherText: aesCipherText ?? this.aesCipherText,
      aesDecryptedText: aesDecryptedText ?? this.aesDecryptedText,
      rsaCipherText: rsaCipherText ?? this.rsaCipherText,
      rsaDecryptedText: rsaDecryptedText ?? this.rsaDecryptedText,
      rsaPublicKey: rsaPublicKey ?? this.rsaPublicKey,
      rsaPrivateKey: rsaPrivateKey ?? this.rsaPrivateKey,
      isBusy: isBusy ?? this.isBusy,
      errorMessage: errorMessage,
    );
  }
}
