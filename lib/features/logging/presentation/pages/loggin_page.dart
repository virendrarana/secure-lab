import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/logging/domain/logging_viewmodel.dart';

import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/info_chip.dart';


class LoggingPage extends ConsumerWidget {
  const LoggingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(loggingViewModelProvider);
    final vm = ref.read(loggingViewModelProvider.notifier);
    final theme = Theme.of(context);

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // Intro / Theory
            SectionCard(
              title: 'Secure Logging & Redaction',
              subtitle:
              'Logs are great for debugging, but can easily leak tokens, emails and other PII.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      InfoChip('Never log tokens / passwords'),
                      InfoChip('Use masking & redaction'),
                      InfoChip('Different logs for debug vs release'),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Below we simulate a sensitive API response and show how naive vs secure logging '
                        'record very different information.',
                  ),
                ],
              ),
            ),

            // Controls
            SectionCard(
              title: 'Controls',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Imagine this is a “/me” or “/login” API call returning user details and tokens. '
                        'Hit the button to simulate that call and see logs.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: state.isBusy ? null : vm.simulateApiCall,
                          icon: const Icon(Icons.play_arrow_rounded, size: 20),
                          label: const Text('Simulate Sensitive API'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: vm.clearLogs,
                          icon: const Icon(Icons.delete_sweep_outlined, size: 20),
                          label: const Text('Clear Logs'),
                        ),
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
                          'Show explanation notes under panels',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Panels: Naive vs Secure logs
            SectionCard(
              title: 'Log Comparison',
              subtitle:
              'Left: naive log (what many apps accidentally do). Right: secure log (what we want).',
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 600;
                  final naivePanel = _LogsPanel(
                    title: '❌ Naive Logs',
                    labelColor: const Color(0xFFEF4444),
                    logs: state.naiveLogs,
                    hint:
                    'Full response dumped. Tokens, emails, card digits and IP may all appear here.',
                  );
                  final securePanel = _LogsPanel(
                    title: '✅ Secure Logs',
                    labelColor: const Color(0xFF22C55E),
                    logs: state.secureLogs,
                    hint:
                    'Sensitive fields are masked or removed. Enough info to debug without leaking secrets.',
                  );

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: naivePanel),
                        const SizedBox(width: 12),
                        Expanded(child: securePanel),
                      ],
                    );
                  } else {
                    return Column(
                      children: [
                        naivePanel,
                        const SizedBox(height: 12),
                        securePanel,
                      ],
                    );
                  }
                },
              ),
            ),

            if (state.showDetails)
              SectionCard(
                title: 'Talking Points for Your Session',
                child: Text(
                  '• Logs often end up in tools like Crashlytics, Sentry, Datadog – treat them like semi-public.\n'
                      '• Avoid logging: access tokens, refresh tokens, passwords, full card numbers, OTPs, government IDs.\n'
                      '• In DEBUG builds you can log more, but still keep an eye on what might leak.\n'
                      '• In RELEASE builds keep logs minimal, sanitized and behind log levels.\n'
                      '• Always assume logs might be seen by more people than you expect.',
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

// ---------------------------------------------------------------------------
// Reusable Logs Panel widget
// ---------------------------------------------------------------------------

class _LogsPanel extends StatelessWidget {
  final String title;
  final String hint;
  final List<String> logs;
  final Color labelColor;

  const _LogsPanel({
    required this.title,
    required this.hint,
    required this.logs,
    required this.labelColor,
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

          // hint
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Text(
              hint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white54,
              ),
            ),
          ),

          const SizedBox(height: 4),

          // logs list
          Container(
            constraints: const BoxConstraints(
              minHeight: 80,
              maxHeight: 220,
            ),
            margin: const EdgeInsets.fromLTRB(8, 4, 8, 10),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF020617),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: logs.isEmpty
                ? Text(
              'No logs yet. Press "Simulate Sensitive API" to generate one.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.white38,
              ),
            )
                : ListView.separated(
              itemCount: logs.length,
              separatorBuilder: (_, __) => const Divider(
                height: 12,
                color: Colors.white10,
              ),
              itemBuilder: (context, index) {
                final log = logs[index];
                return Text(
                  log,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    color: Color(0xFFE5E7EB),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
