import 'package:flutter/material.dart';
import 'package:secure_lab/features/app_lock/presentation/app_lock_page.dart';
import 'package:secure_lab/features/logging/presentation/pages/loggin_page.dart';
import 'package:secure_lab/features/network_security/presentation/network_security_page.dart';
import 'package:secure_lab/features/screen_security/presentation/screen_security_page.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../encryption/presentation/pages/encryption_page.dart';
import '../../../storage/presentation/pages/storage_page.dart';
import '../../../code_protection/presentation/pages/code_protection_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _TabInfo(
        title: 'Encryption Lab',
        page: EncryptionPage(),
        icon: Icons.lock_outline,
      ),
      const _TabInfo(
        title: 'Secure Storage',
        page: StoragePage(),
        icon: Icons.sd_storage_outlined,
      ),
      const _TabInfo(
        title: 'Code Protection',
        page: CodeProtectionPage(),
        icon: Icons.code_outlined,
      ),
      const _TabInfo(
        title: 'Secure Logging',
        page: LoggingPage(),
        icon: Icons.article_outlined,
      ),
      const _TabInfo(
        title: 'Screen Security',
        page: ScreenSecurityPage(),
        icon: Icons.visibility_off_outlined,
      ),
      const _TabInfo(
        title: 'App Lock',
        page: AppLockPage(),
        icon: Icons.lock_clock_outlined,
      ),
      const _TabInfo(
        title: 'Network Security',
        page: NetworkSecurityPage(),
        icon: Icons.wifi_lock_outlined,
      ),
    ];

    final current = pages[_index];

    return AppScaffold(
      title: current.title,
      body: current.page,
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF020617),
        indicatorColor: const Color(0xFF111827),
        selectedIndex: _index,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        onDestinationSelected: (value) {
          setState(() => _index = value);
        },
        destinations: [
          for (final p in pages)
            NavigationDestination(
              icon: Icon(p.icon),
              label: p.title.split(' ').first,
            ),
        ],
      ),
    );
  }
}

class _TabInfo {
  final String title;
  final Widget page;
  final IconData icon;

  const _TabInfo({
    required this.title,
    required this.page,
    required this.icon,
  });
}
