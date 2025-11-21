import 'package:flutter/material.dart';

import '../../../../core/widgets/section_card.dart';
import '../../domain/crypto_service.dart';
import '../viewmodels/encryption_state.dart';
import '../viewmodels/encryption_viewmodel.dart';

class RSAPanel extends StatelessWidget {
  final EncryptionState state;
  final EncryptionViewModel viewModel;

  const RSAPanel({
    super.key,
    required this.state,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = state.selectedAlgo == EncryptionAlgorithm.rsa;
    final theme = Theme.of(context);

    final hasKeys = state.rsaPublicKey != null && state.rsaPrivateKey != null;
    final keyInfo = CryptoService(); // only for formatting; could also inject

    return SectionCard(
      title: 'RSA Demo (Asymmetric)',
      subtitle:
      'Public key encrypts, private key decrypts. Private key must be kept secret.',
      child: Opacity(
        opacity: isActive ? 1.0 : 0.5,
        child: IgnorePointer(
          ignoring: !isActive,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1. Generate an RSA key pair.\n'
                    '2. Encrypt with the PUBLIC key.\n'
                    '3. Decrypt with the PRIVATE key.',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: viewModel.generateRsaKeys,
                      icon: const Icon(Icons.vpn_key_outlined, size: 18),
                      label: const Text('Generate Keys'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: viewModel.encryptRsa,
                      icon: const Icon(Icons.lock_outline, size: 18),
                      label: const Text('Encrypt with Public Key'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: viewModel.decryptRsa,
                  icon: const Icon(Icons.lock_open_outlined, size: 18),
                  label: const Text('Decrypt with Private Key'),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Public Key (for sharing)',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF020617),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Text(
                  !hasKeys
                      ? 'No keys yet. Tap "Generate Keys".'
                      : keyInfo.formatPublicKey(state.rsaPublicKey!),
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Private Key (KEEP SECRET)',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.redAccent,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF020617),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Text(
                  !hasKeys
                      ? 'Private key will appear here and should NEVER leave the device in a real app.'
                      : keyInfo.formatPrivateKey(state.rsaPrivateKey!),
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Cipher Text (Base64)',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF020617),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Text(
                  state.rsaCipherText.isEmpty
                      ? 'RSA cipher text will appear here.'
                      : state.rsaCipherText,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Decrypted Text',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF020617),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Text(
                  state.rsaDecryptedText.isEmpty
                      ? 'Decrypted RSA text will appear here.'
                      : state.rsaDecryptedText,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
