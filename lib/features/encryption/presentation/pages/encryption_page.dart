import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/info_chip.dart';
import '../viewmodels/encryption_state.dart';
import '../viewmodels/encryption_viewmodel.dart';
import '../widgets/aes_panel.dart';
import '../widgets/rsa_panel.dart';

class EncryptionPage extends ConsumerWidget {
  const EncryptionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(encryptionViewModelProvider);
    final viewModel = ref.read(encryptionViewModelProvider.notifier);

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // Intro / Theory section
        SectionCard(
          title: 'Encryption Playground',
          subtitle:
          'Understand symmetric (AES) vs asymmetric (RSA) encryption with live demos.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  InfoChip('Symmetric: same key for encrypt & decrypt'),
                  InfoChip('Asymmetric: public key encrypts, private key decrypts'),
                  InfoChip('AES: fast, good for bulk data'),
                  InfoChip('RSA: great for key exchange & signatures'),
                ],
              ),
              SizedBox(height: 12),
              Text(
                'Type any text below and switch between AES (symmetric) and RSA (asymmetric) '
                    'to see how the same plaintext looks when encrypted using different algorithms.',
              ),
            ],
          ),
        ),

        // Shared plaintext input + algo switch
        SectionCard(
          title: 'Input & Algorithm',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToggleButtons(
                isSelected: [
                  state.selectedAlgo == EncryptionAlgorithm.aes,
                  state.selectedAlgo == EncryptionAlgorithm.rsa,
                ],
                borderRadius: BorderRadius.circular(999),
                onPressed: (index) {
                  viewModel.setAlgorithm(
                      index == 0 ? EncryptionAlgorithm.aes : EncryptionAlgorithm.rsa);
                },
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text('AES (Symmetric)'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text('RSA (Asymmetric)'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                maxLines: 3,
                minLines: 2,
                onChanged: viewModel.updatePlainText,
                decoration: const InputDecoration(
                  labelText: 'Plaintext',
                  hintText: 'Enter something you want to protect...',
                ),
              ),
              const SizedBox(height: 8),
              if (state.errorMessage != null)
                Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
            ],
          ),
        ),

        // AES Panel
        AESPanel(state: state, viewModel: viewModel),

        // RSA Panel
        RSAPanel(state: state, viewModel: viewModel),
      ],
    );
  }
}
