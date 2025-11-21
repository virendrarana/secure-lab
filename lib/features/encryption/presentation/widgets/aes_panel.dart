import 'package:flutter/material.dart';

import '../../../../core/widgets/section_card.dart';
import '../viewmodels/encryption_state.dart';
import '../viewmodels/encryption_viewmodel.dart';

class AESPanel extends StatelessWidget {
  final EncryptionState state;
  final EncryptionViewModel viewModel;

  const AESPanel({
    super.key,
    required this.state,
    required this.viewModel,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = state.selectedAlgo == EncryptionAlgorithm.aes;
    final theme = Theme.of(context);

    return SectionCard(
      title: 'AES Demo (Symmetric)',
      subtitle: 'Same secret key is used for both encryption and decryption.',
      child: Opacity(
        opacity: isActive ? 1.0 : 0.5,
        child: IgnorePointer(
          ignoring: !isActive,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1. Press ENCRYPT to convert your plaintext into base64 cipher text.\n'
                    '2. Press DECRYPT to get your original text back using the same AES key.',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: viewModel.encryptAes,
                      icon: const Icon(Icons.lock_outline, size: 18),
                      label: const Text('Encrypt with AES'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: viewModel.decryptAes,
                      icon: const Icon(Icons.lock_open_outlined, size: 18),
                      label: const Text('Decrypt with AES'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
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
                  state.aesCipherText.isEmpty
                      ? 'No AES cipher yet. Encrypt something!'
                      : state.aesCipherText,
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
                  state.aesDecryptedText.isEmpty
                      ? 'Decrypted text will appear here.'
                      : state.aesDecryptedText,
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
