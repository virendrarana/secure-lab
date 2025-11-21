import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/storage/domain/storage_viewmodel.dart';

import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/info_chip.dart';

class StoragePage extends ConsumerStatefulWidget {
  const StoragePage({super.key});

  @override
  ConsumerState<StoragePage> createState() => _StoragePageState();
}

class _StoragePageState extends ConsumerState<StoragePage> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    // Schedule after first frame so channels/plugins are ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_initialized) {
        _initialized = true;
        ref.read(storageViewModelProvider.notifier).loadInitial();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(storageViewModelProvider);
    final vm = ref.read(storageViewModelProvider.notifier);
    final theme = Theme.of(context);

    return AbsorbPointer(
      absorbing: state.isBusy,
      child: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              // Theory / Intro
              SectionCard(
                title: 'Secure vs Insecure Storage',
                subtitle:
                'Same value stored in two different ways – one attacker-friendly, one attacker-resistant.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        InfoChip('SharedPreferences: plain text key-value'),
                        InfoChip('SecureStorage: Keychain / Keystore'),
                        InfoChip('Never store tokens in plain text'),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Imagine this value is an access token, refresh token, or session ID. '
                          'Where you store it decides how easy it is for an attacker to steal.',
                    ),
                  ],
                ),
              ),

              // Shared input
              SectionCard(
                title: 'Value to Store',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      onChanged: vm.updateInput,
                      decoration: const InputDecoration(
                        labelText: 'Sensitive value (e.g. token_123)',
                        hintText:
                        'This will be stored insecurely and securely for comparison.',
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (state.errorMessage != null)
                      Text(
                        state.errorMessage!,
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),

              // Insecure panel
              SectionCard(
                title: 'Insecure Storage (SharedPreferences)',
                subtitle:
                'Plain text stored in SharedPreferences. Easy to read on a rooted/emulator device.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'This simulates what many apps accidentally do: store tokens and PII directly in '
                          'SharedPreferences. On a rooted device or emulator, these can be read as plain text.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFB91C1C),
                            ),
                            onPressed: vm.saveInsecure,
                            icon: const Icon(
                              Icons.warning_amber_rounded,
                              size: 18,
                            ),
                            label: const Text('Save Insecurely'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: vm.clearInsecure,
                            icon: const Icon(Icons.delete_outline, size: 18),
                            label: const Text('Clear Insecure'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '“Developer / Attacker View”',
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
                        color: const Color(0xFF111827),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFB91C1C)),
                      ),
                      child: Text(
                        state.insecureStored == null
                            ? 'Nothing stored yet. Save to see the raw value.\n\n'
                            'On a real device, this lives in a .xml/.db file that can be read if the device is compromised.'
                            : 'Key: insecure_demo_token\nValue: ${state.insecureStored}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Secure panel
              SectionCard(
                title: 'Secure Storage (Keychain / Keystore)',
                subtitle:
                'FlutterSecureStorage uses the platform key store. Harder to extract even on a compromised device.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Here we use FlutterSecureStorage which talks to iOS Keychain / Android Keystore. '
                          'The OS stores the data encrypted with hardware-backed keys where possible.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: vm.saveSecure,
                            icon: const Icon(Icons.lock_outline, size: 18),
                            label: const Text('Save Securely'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: vm.clearSecure,
                            icon: const Icon(Icons.delete_forever_outlined, size: 18),
                            label: const Text('Clear Secure'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '“Developer View” from inside the app',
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
                        border: Border.all(color: const Color(0xFF22C55E)),
                      ),
                      child: Text(
                        state.secureStored == null
                            ? 'Nothing stored securely yet. Save to see how we still can read it '
                            'PROGRAMMATICALLY while the OS keeps it encrypted at rest.'
                            : 'Key: secure_demo_token\nValue (programmatic): ${state.secureStored}\n\n'
                            'Note: On the file system, this is encrypted and tied to the device / user.',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (state.isBusy)
            const Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
