import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/app_lock/domain/app_lock_viewmodel.dart';

import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/info_chip.dart';


class AppLockPage extends ConsumerWidget {
  const AppLockPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appLockViewModelProvider);
    final vm = ref.read(appLockViewModelProvider.notifier);
    final theme = Theme.of(context);

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // Intro / theory
            SectionCard(
              title: 'App Lock & Biometric Re-auth',
              subtitle:
              'Require fingerprint/Face ID or device PIN before showing sensitive sections.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      InfoChip('Biometric / device auth'),
                      InfoChip('Re-auth before critical actions'),
                      InfoChip('Defense in depth'),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Even if the app is already open, it can “lock” specific screens or actions. '
                        'For example: viewing saved cards, downloading statements, or changing KYC details.',
                  ),
                ],
              ),
            ),

            // Device capability section
            SectionCard(
              title: 'Device Capability Check',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        state.canCheckBiometrics
                            ? Icons.verified_user_outlined
                            : Icons.error_outline,
                        size: 20,
                        color: state.canCheckBiometrics
                            ? const Color(0xFF22C55E)
                            : const Color(0xFFEF4444),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.canCheckBiometrics
                              ? 'Biometrics or device credentials are supported on this device.'
                              : 'Biometrics/device auth not available (emulator, web, or unsupported device).',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (!Platform.isAndroid && !Platform.isIOS)
                    Text(
                      'Note: LocalAuth works only on Android/iOS. On other platforms this is a conceptual demo.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white54,
                      ),
                    ),
                ],
              ),
            ),

            // Lock / unlock controls
            SectionCard(
              title: 'Lock / Unlock Sensitive Area',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Use the buttons below to “lock” and “unlock” the sensitive section on this page. '
                        'Unlock triggers a biometric/device auth flow using local_auth.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: state.isBusy
                              ? null
                              : (state.canCheckBiometrics ? vm.authenticate : null),
                          icon: const Icon(Icons.lock_open_rounded, size: 18),
                          label: const Text('Unlock with Biometrics'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: state.isBusy ? null : vm.lock,
                          icon: const Icon(Icons.lock_outline, size: 18),
                          label: const Text('Lock Again'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (state.message != null)
                    Text(
                      state.message!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                ],
              ),
            ),

            // Sensitive content area
            SectionCard(
              title: 'Sensitive Area (Demo Vault)',
              subtitle:
              'This simulates a screen that only shows when the user has recently authenticated.',
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: animation,
                  child: child,
                ),
                child: state.isUnlocked
                    ? _UnlockedVault(
                  key: const ValueKey('unlocked'),
                )
                    : _LockedVault(
                  key: const ValueKey('locked'),
                ),
              ),
            ),

            // Talking points
            SectionCard(
              title: 'Talking Points for Your Session',
              child: Text(
                '• Do not rely ONLY on app start login – add re-auth for sensitive flows.\n'
                    '• Typical triggers for re-auth:\n'
                    '  – Viewing full card numbers or account details.\n'
                    '  – Changing phone/email, resetting PIN, enabling high-risk features.\n'
                    '  – Opening “Statements”, “KYC docs”, “Download data”.\n'
                    '• Combine with screen security (FLAG_SECURE) for extra protection.\n'
                    '• UX balance: allow the user to choose “Don’t ask me again for X minutes” carefully.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
            ),
          ],
        ),

        if (state.isBusy)
          const Positioned.fill(
            child: IgnorePointer(
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }
}

class _LockedVault extends StatelessWidget {
  const _LockedVault({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF020617),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.lock,
            size: 40,
            color: Colors.white.withOpacity(0.8),
          ),
          const SizedBox(height: 8),
          Text(
            'Locked',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Authenticate to view the “sensitive” data below.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class _UnlockedVault extends StatelessWidget {
  const _UnlockedVault({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF022C22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF22C55E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.shield_moon_outlined,
                size: 28,
                color: Color(0xFF4ADE80),
              ),
              const SizedBox(width: 8),
              Text(
                'Demo Vault (Unlocked)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'You can pretend this section shows:\n'
                '• Full account numbers\n'
                '• Downloadable PDF statements\n'
                '• KYC documents or QR codes\n\n'
                'In a real app, we’d hide this until the user passes biometric/device auth.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
