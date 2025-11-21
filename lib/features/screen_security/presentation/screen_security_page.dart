import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/screen_security/domain/screen_security_viewmodel.dart';

import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/info_chip.dart';


class ScreenSecurityPage extends ConsumerWidget {
  const ScreenSecurityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(screenSecurityViewModelProvider);
    final vm = ref.read(screenSecurityViewModelProvider.notifier);
    final theme = Theme.of(context);

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // Intro / theory
            SectionCard(
              title: 'Screen Security (FLAG_SECURE)',
              subtitle:
              'Block screenshots & hide app content from recent-apps preview for sensitive screens.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      InfoChip('Protect OTP / KYC / card details'),
                      InfoChip('FLAG_SECURE on Android'),
                      InfoChip('UX-level security'),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Even if your storage and network are secure, someone can still capture data with a '
                        'screenshot or by looking at the recent-apps preview. Many banking/KYC apps block this.',
                  ),
                ],
              ),
            ),

            // Demo controls
            SectionCard(
              title: 'Live Demo',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Use the toggle below to enable/disable screen protection for this app window.\n'
                        'Then try:\n'
                        '• Taking a screenshot.\n'
                        '• Opening the Android “Recents” view.\n\n'
                        'On Android, with protection ON, you should see a blank/black preview and screenshot attempts '
                        'should fail.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Switch(
                        value: state.isProtected,
                        onChanged: (_) => vm.toggleProtection(),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.isProtected
                              ? 'Protection ON – screenshots blocked (Android)'
                              : 'Protection OFF – screenshots allowed',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: state.isBusy ? null : vm.toggleProtection,
                    icon: Icon(
                      state.isProtected
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      size: 18,
                    ),
                    label: Text(
                      state.isProtected
                          ? 'Disable Screen Protection'
                          : 'Enable Screen Protection',
                    ),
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
                  if (!Platform.isAndroid) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Note: Full FLAG_SECURE behavior is Android-specific. On iOS, similar behavior requires '
                          'different APIs and often focuses on blurring/hiding content when app goes to background.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white54,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Talking points
            SectionCard(
              title: 'Talking Points for Your Session',
              child: Text(
                '• Use this only on truly sensitive screens (e.g., OTP entry, full card details, KYC docs).\n'
                    '• Combine with:\n'
                    '  – Inactivity timeout (auto-lock screen after N minutes).\n'
                    '  – Re-auth (PIN/biometrics) before high-risk actions.\n'
                    '• UX trade-off: Some users want screenshots for support; you can allow them in non-sensitive areas.\n'
                    '• This is a *defense-in-depth* feature – it doesn’t replace encryption or secure storage.',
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
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          ),
      ],
    );
  }
}
