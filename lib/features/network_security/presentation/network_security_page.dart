import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:secure_lab/features/network_security/domain/network_security_state.dart';
import 'package:secure_lab/features/network_security/domain/network_security_viewmodel.dart';

import '../../../../core/widgets/section_card.dart';
import '../../../../core/widgets/info_chip.dart';


class NetworkSecurityPage extends ConsumerWidget {
  const NetworkSecurityPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(networkSecurityViewModelProvider);
    final vm = ref.read(networkSecurityViewModelProvider.notifier);
    final theme = Theme.of(context);

    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // Intro / Theory
            SectionCard(
              title: 'Network Security Lab',
              subtitle:
              'Simulate API calls and see how small choices (HTTP vs HTTPS, token in URL vs header) change security.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      InfoChip('Always use HTTPS'),
                      InfoChip('Never put token in URL'),
                      InfoChip('Certificate pinning for high-risk'),
                    ],
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Here we don’t actually hit a real server – we just build a “pretend” request/response '
                        'to show what leaks where.',
                  ),
                ],
              ),
            ),

            // Inputs + mode toggle
            SectionCard(
              title: 'Inputs & Mode',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'This token behaves like an access token or session ID. The mode decides how we send it.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'User ID',
                    ),
                    onChanged: vm.updateUserId,
                    controller: TextEditingController(text: state.userId)
                      ..selection = TextSelection.fromPosition(
                        TextPosition(offset: state.userId.length),
                      ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Access Token (fake)',
                    ),
                    onChanged: vm.updateToken,
                    controller: TextEditingController(text: state.token)
                      ..selection = TextSelection.fromPosition(
                        TextPosition(offset: state.token.length),
                      ),
                  ),
                  const SizedBox(height: 16),
                  ToggleButtons(
                    isSelected: [
                      state.mode == NetworkMode.insecure,
                      state.mode == NetworkMode.secure,
                    ],
                    borderRadius: BorderRadius.circular(999),
                    onPressed: (index) {
                      vm.setMode(
                        index == 0 ? NetworkMode.insecure : NetworkMode.secure,
                      );
                    },
                    children: const [
                      Padding(
                        padding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text('Insecure (HTTP + token in URL)'),
                      ),
                      Padding(
                        padding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text('Secure (HTTPS + header)'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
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
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: state.isBusy ? null : vm.simulateRequest,
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text('Simulate Request'),
                  ),
                ],
              ),
            ),

            // Request / Response panels
            SectionCard(
              title: 'Request & Response Preview',
              subtitle:
              'Notice how the URL, headers and body change between insecure and secure modes.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CodeBox(
                    title: 'Request',
                    code: state.requestPreview.isEmpty
                        ? '// Press "Simulate Request" to see the built request here.'
                        : state.requestPreview,
                  ),
                  const SizedBox(height: 12),
                  _CodeBox(
                    title: 'Response (same in both modes)',
                    code: state.responsePreview.isEmpty
                        ? '// Simulated 200 OK response will appear here.'
                        : state.responsePreview,
                  ),
                  if (state.showDetails) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Talking points:\n'
                          '• In insecure mode, the token appears in the URL query string.\n'
                          '  – This can leak via server logs, proxies, analytics, browser history.\n'
                          '• In secure mode, the token lives in the Authorization header and all traffic goes over HTTPS.\n'
                          '• HTTPS (TLS) protects confidentiality + integrity of data in transit.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Certificate pinning section
            SectionCard(
              title: 'Certificate Pinning (Concept)',
              subtitle:
              'Extra layer: ensure you are talking to the real server, not someone with a forged cert.',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'When is pinning useful?\n'
                        '• High-risk apps (banking, trading, healthcare).\n'
                        '• When you want to reduce the impact of compromised CAs or local MITM proxies.\n',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _CodeBox(
                    title: 'Dart IO Pinning Snippet (Conceptual)',
                    code: ref
                        .read(networkSecurityServiceProvider)
                        .pinningSnippet,
                    small: true,
                  ),
                  if (state.showDetails) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Notes for your session:\n'
                          '• You ship a copy of the server certificate/public key in the app.\n'
                          '• At runtime, you only trust connections that present that certificate.\n'
                          '• Pinning can cause issues if certs rotate – design a safe rotation strategy.\n'
                          '• It complements HTTPS; it does not replace it.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ],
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

class _CodeBox extends StatelessWidget {
  final String title;
  final String code;
  final bool small;

  const _CodeBox({
    required this.title,
    required this.code,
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
            decoration: const BoxDecoration(
              color: Color(0xFF020617),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Text(
              title,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          // code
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
