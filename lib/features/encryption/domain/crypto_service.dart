import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as enc;
import 'package:pointycastle/export.dart' as pc;

/// CryptoService
///
/// MODEL layer (pure logic, no Flutter/Riverpod here).
/// - Provides AES (symmetric) encryption/decryption.
/// - Provides RSA (asymmetric) keypair generation + encrypt/decrypt.
class CryptoService {
  // --- AES (Symmetric) ---

  /// For demo purposes, we use a static 32-byte key.
  /// In a real app, this should be derived & protected.
  final _aesKey = enc.Key.fromUtf8('32-characters-secret-key-demo!!!');
  final _aesIv = enc.IV.fromLength(16); // 16 bytes IV for AES

  String encryptAes(String plainText) {
    final encrypter = enc.Encrypter(enc.AES(_aesKey));
    final encrypted = encrypter.encrypt(plainText, iv: _aesIv);
    return encrypted.base64;
  }

  String decryptAes(String base64CipherText) {
    final encrypter = enc.Encrypter(enc.AES(_aesKey));
    final encrypted = enc.Encrypted.fromBase64(base64CipherText);
    return encrypter.decrypt(encrypted, iv: _aesIv);
  }

  // --- RSA (Asymmetric) ---

  pc.AsymmetricKeyPair<pc.RSAPublicKey, pc.RSAPrivateKey> generateRsaKeyPair({
    int bitLength = 2048,
  }) {
    final secureRandom = pc.FortunaRandom();
    final random = Random.secure();
    final seeds = List<int>.generate(32, (_) => random.nextInt(256));
    secureRandom.seed(pc.KeyParameter(Uint8List.fromList(seeds)));

    final rsaParams = pc.RSAKeyGeneratorParameters(BigInt.parse('65537'), bitLength, 64);
    final keyGen = pc.RSAKeyGenerator()
      ..init(pc.ParametersWithRandom(rsaParams, secureRandom));

    final pair = keyGen.generateKeyPair();
    return pc.AsymmetricKeyPair<pc.RSAPublicKey, pc.RSAPrivateKey>(
      pair.publicKey as pc.RSAPublicKey,
      pair.privateKey as pc.RSAPrivateKey,
    );
  }

  String encryptRsa(String plainText, pc.RSAPublicKey publicKey) {
    final cipher = pc.OAEPEncoding(pc.RSAEngine())
      ..init(
        true,
        pc.PublicKeyParameter<pc.RSAPublicKey>(publicKey),
      );
    final input = Uint8List.fromList(utf8.encode(plainText));
    final output = _processBlocks(cipher, input);
    return base64Encode(output);
  }

  String decryptRsa(String base64CipherText, pc.RSAPrivateKey privateKey) {
    final cipher = pc.OAEPEncoding(pc.RSAEngine())
      ..init(
        false,
        pc.PrivateKeyParameter<pc.RSAPrivateKey>(privateKey),
      );
    final input = base64Decode(base64CipherText);
    final output = _processBlocks(cipher, input);
    return utf8.decode(output);
  }

  Uint8List _processBlocks(pc.AsymmetricBlockCipher engine, Uint8List input) {
    final chunkSize = engine.inputBlockSize;
    final output = <int>[];

    for (var offset = 0; offset < input.length; offset += chunkSize) {
      final end = (offset + chunkSize < input.length) ? offset + chunkSize : input.length;
      final chunk = input.sublist(offset, end);
      output.addAll(engine.process(chunk));
    }

    return Uint8List.fromList(output);
  }

  /// Utility to display keys neatly in UI
  String formatPublicKey(pc.RSAPublicKey key) {
    return 'n: ${key.modulus}\n\n'
        'e: ${key.exponent}';
  }

  String formatPrivateKey(pc.RSAPrivateKey key) {
    return 'n: ${key.modulus}\n\n'
        'd: ${key.privateExponent}';
  }
}
