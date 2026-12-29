import 'package:launch_at_startup/launch_at_startup.dart';

class StartupService {
  Future<void> setEnabled(bool enabled) async {
    if (!LaunchAtLogin.isSupported()) return;
    final launchAtLogin = LaunchAtLogin.create();
    if (launchAtLogin == null) return;
    try {
      if (enabled) {
        launchAtLogin.enable();
      } else {
        launchAtLogin.disable();
      }
    } finally {
      launchAtLogin.dispose();
    }
  }

  bool isEnabled() {
    if (!LaunchAtLogin.isSupported()) return false;
    final launchAtLogin = LaunchAtLogin.create();
    if (launchAtLogin == null) return false;
    try {
      return launchAtLogin.isEnabled;
    } finally {
      launchAtLogin.dispose();
    }
  }
}
