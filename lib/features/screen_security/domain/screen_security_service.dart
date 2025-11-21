import 'dart:io';

import 'package:flutter_windowmanager/flutter_windowmanager.dart';

/// Service responsible for enabling/disabling FLAG_SECURE on Android.
///
/// On iOS/other platforms, calls are no-ops (but you can still explain the concept).
class ScreenSecurityService {
  Future<void> enableSecureFlag() async {
    if (Platform.isAndroid) {
      await FlutterWindowManager.addFlags(FlutterWindowManager.FLAG_SECURE);
    }
  }

  Future<void> disableSecureFlag() async {
    if (Platform.isAndroid) {
      await FlutterWindowManager.clearFlags(FlutterWindowManager.FLAG_SECURE);
    }
  }
}
