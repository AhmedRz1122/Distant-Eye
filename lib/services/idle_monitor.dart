import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:win32/win32.dart';

class IdleMonitor {
  Future<Duration> idleTime() async {
    if (Platform.isWindows) {
      return Duration(milliseconds: _windowsIdleMs());
    }
    if (Platform.isLinux) {
      return Duration(milliseconds: await _linuxIdleMs());
    }
    return Duration.zero;
  }

  int _windowsIdleMs() {
    final info = calloc<LASTINPUTINFO>();
    try {
      info.ref.cbSize = sizeOf<LASTINPUTINFO>();
      if (!GetLastInputInfo(info)) return 0;
      final idle = GetTickCount() - info.ref.dwTime;
      return idle < 0 ? 0 : idle;
    } finally {
      calloc.free(info);
    }
  }

  Future<int> _linuxIdleMs() async {
    try {
      final result = await Process.run('xprintidle', const []);
      if (result.exitCode == 0) {
        return int.tryParse(result.stdout.toString().trim()) ?? 0;
      }
    } catch (_) {
      // Fall through when xprintidle is not installed.
    }
    return 0;
  }
}
