import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/code_protection/domain/code_protection_service.dart';
import 'package:secure_lab/features/code_protection/domain/code_protection_state.dart';
import 'package:secure_lab/features/code_protection/domain/code_protection_viewmodel.dart';

import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/info_chip.dart';


class CodeProtectionPage extends ConsumerWidget {
  const CodeProtectionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(codeProtectionViewModelProvider);
    final vm = ref.read(codeProtectionViewModelProvider.notifier);
    final service = vm.service;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // 🔹 Theory intro
        SectionCard(
          title: 'Code Protection & Secrets',
          subtitle:
          'Even if your app is compiled, attackers can decompile it. Protect names, logic, and secrets.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  InfoChip('APK/IPA can be decompiled'),
                  InfoChip('Obfuscation hides names & structure'),
                  InfoChip('Secrets belong on the server'),
                ],
              ),
              SizedBox(height: 12),
              Text(
                'On this screen you can switch between:\n'
                    '1. Obfuscation: how decompiled code looks before vs after.\n'
                    '2. Secrets: why we never hardcode secret keys in the app.',
              ),
            ],
          ),
        ),

        // 🔹 Tab toggle
        SectionCard(
          title: 'Focus Area',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToggleButtons(
                isSelected: [
                  state.selectedTab == CodeProtectionTab.obfuscation,
                  state.selectedTab == CodeProtectionTab.secrets,
                ],
                borderRadius: BorderRadius.circular(999),
                onPressed: (index) {
                  vm.setTab(
                    index == 0
                        ? CodeProtectionTab.obfuscation
                        : CodeProtectionTab.secrets,
                  );
                },
                children: const [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text('Obfuscation'),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text('Secrets in Code'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Switch(
                    value: state.showDetails,
                    onChanged: (_) => vm.toggleDetails(),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Show theory notes under each snippet',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 🔹 Panels
        if (state.selectedTab == CodeProtectionTab.obfuscation)
          _ObfuscationPanel(
            service: service,
            showDetails: state.showDetails,
          )
        else
          _SecretsPanel(
            service: service,
            showDetails: state.showDetails,
          ),

        const SizedBox(height: 12),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Obfuscation Panel
// ---------------------------------------------------------------------------

class _ObfuscationPanel extends StatelessWidget {
  final CodeProtectionService service;
  final bool showDetails;

  const _ObfuscationPanel({
    required this.service,
    required this.showDetails,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SectionCard(
      title: 'Obfuscation Demo',
      subtitle:
      'Simulated decompiled Dart code before and after applying obfuscation.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Idea for live explanation:\n'
                '• Left: code decompiled from a non-obfuscated build.\n'
                '• Right: code decompiled from an obfuscated build.\n'
                'Notice how names become meaningless, making reverse engineering harder.',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 16),

          // Side-by-side snippets
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _CodeSnippetCard(
                      title: 'Before Obfuscation',
                      labelColor: const Color(0xFFEF4444),
                      code: service.beforeObfuscationSnippet,
                    )),
                    const SizedBox(width: 12),
                    Expanded(child: _CodeSnippetCard(
                      title: 'After Obfuscation',
                      labelColor: const Color(0xFF22C55E),
                      code: service.afterObfuscationSnippet,
                    )),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _CodeSnippetCard(
                      title: 'Before Obfuscation',
                      labelColor: const Color(0xFFEF4444),
                      code: service.beforeObfuscationSnippet,
                    ),
                    const SizedBox(height: 12),
                    _CodeSnippetCard(
                      title: 'After Obfuscation',
                      labelColor: const Color(0xFF22C55E),
                      code: service.afterObfuscationSnippet,
                    ),
                  ],
                );
              }
            },
          ),

          const SizedBox(height: 16),
          Text(
            'Build command for obfuscated release (for your session slides):',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 6),
          _CodeSnippetCard(
            title: 'Flutter build (CLI)',
            labelColor: const Color(0xFF3B82F6),
            code: service.obfuscationCommand,
            small: true,
          ),
          if (showDetails) ...[
            const SizedBox(height: 12),
            Text(
              'Notes you can mention while presenting:\n'
                  '• `--obfuscate` renames symbols (classes, methods, fields).\n'
                  '• `--split-debug-info` stores a mapping file so you can debug crashes later.\n'
                  '• Obfuscation is NOT encryption; it just makes reverse engineering much harder.\n'
                  '• Real secrets should still not live in the app, even if obfuscated.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white70,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Secrets Panel
// ---------------------------------------------------------------------------

class _SecretsPanel extends StatelessWidget {
  final CodeProtectionService service;
  final bool showDetails;

  const _SecretsPanel({
    required this.service,
    required this.showDetails,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SectionCard(
      title: 'Secrets in Code',
      subtitle:
      'Why we never hardcode API secrets in Flutter, even with obfuscation enabled.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Imagine someone decompiles your APK/IPA. What can they see?',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 600;
              if (isWide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _CodeSnippetCard(
                        title: '❌ Bad: Secrets in Client',
                        labelColor: const Color(0xFFEF4444),
                        code: service.badSecretsSnippet,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _CodeSnippetCard(
                        title: '✅ Better: Secrets on Server',
                        labelColor: const Color(0xFF22C55E),
                        code: service.goodSecretsSnippet,
                      ),
                    ),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _CodeSnippetCard(
                      title: '❌ Bad: Secrets in Client',
                      labelColor: const Color(0xFFEF4444),
                      code: service.badSecretsSnippet,
                    ),
                    const SizedBox(height: 12),
                    _CodeSnippetCard(
                      title: '✅ Better: Secrets on Server',
                      labelColor: const Color(0xFF22C55E),
                      code: service.goodSecretsSnippet,
                    ),
                  ],
                );
              }
            },
          ),
          if (showDetails) ...[
            const SizedBox(height: 12),
            Text(
              'Talking points for your session:\n'
                  '• Attackers can extract ANY string literal from your app (API keys, URLs, feature flags).\n'
                  '• Even with obfuscation, strings are still visible in memory / binary.\n'
                  '• Secret keys (Stripe secret, Firebase admin, JWT signing keys) must live on the server.\n'
                  '• The app should only hold:\n'
                  '  – Public identifiers (publishable keys, client IDs) and\n'
                  '  – Short-lived tokens issued by your backend.\n',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white70,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable Code Snippet Card
// ---------------------------------------------------------------------------

class _CodeSnippetCard extends StatelessWidget {
  final String title;
  final String code;
  final Color labelColor;
  final bool small;

  const _CodeSnippetCard({
    required this.title,
    required this.code,
    required this.labelColor,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF020617),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: labelColor.withOpacity(0.12),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: labelColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // code body
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: small ? 260 : 320,
              ),
              child: Text(
                code,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11.5,
                  color: Color(0xFFE5E7EB),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
