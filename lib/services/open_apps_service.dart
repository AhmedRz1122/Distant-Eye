import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:path/path.dart' as p;
import 'package:win32/win32.dart';

import '../models/open_app_window.dart';

class OpenAppsService {
  List<OpenAppWindow> listOpenApps() {
    if (Platform.isWindows) return _windowsOpenApps();
    if (Platform.isLinux) return _linuxOpenApps();
    return const [];
  }

  void focus(OpenAppWindow app) {
    if (!Platform.isWindows || app.handle == 0) return;
    final hwnd = HWND(Pointer.fromAddress(app.handle));
    if (IsIconic(hwnd)) {
      ShowWindow(hwnd, SW_RESTORE);
    }
    SetForegroundWindow(hwnd);
  }

  List<OpenAppWindow> _windowsOpenApps() {
    final windows = <OpenAppWindow>[];
    final currentPid = GetCurrentProcessId();
    final foreground = GetForegroundWindow();

    final callback = NativeCallable<WNDENUMPROC>.isolateLocal((
      Pointer hwndPtr,
      int lParam,
    ) {
      final hwnd = HWND(hwndPtr);
      final app = _readWindow(hwnd, currentPid, foreground);
      if (app != null) windows.add(app);
      return TRUE;
    }, exceptionalReturn: TRUE);

    try {
      EnumWindows(callback.nativeFunction, const LPARAM(0));
    } finally {
      callback.close();
    }

    windows.sort((a, b) {
      if (a.isForeground != b.isForeground) return a.isForeground ? -1 : 1;
      if (a.isMinimized != b.isMinimized) return a.isMinimized ? 1 : -1;
      return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
    });
    return windows;
  }

  OpenAppWindow? _readWindow(HWND hwnd, int currentPid, HWND foreground) {
    if (!IsWindowVisible(hwnd)) return null;

    final owner = GetWindow(hwnd, GW_OWNER).value;
    if (owner.address != 0) return null;

    final exStyle = GetWindowLongPtr(hwnd, GWL_EXSTYLE).value;
    if ((exStyle & WS_EX_TOOLWINDOW) != 0) return null;

    if (_isCloaked(hwnd)) return null;

    final title = _windowTitle(hwnd);
    if (title.isEmpty || _ignoredTitles.contains(title)) return null;

    final pidPtr = calloc<Uint32>();
    late final int pid;
    try {
      GetWindowThreadProcessId(hwnd, pidPtr);
      pid = pidPtr.value;
    } finally {
      calloc.free(pidPtr);
    }
    if (pid == 0 || pid == currentPid) return null;

    final minimized = IsIconic(hwnd);
    if (!minimized && !_hasUsableSize(hwnd)) return null;

    final processPath = _processPath(pid);
    final processName = processPath.isEmpty
        ? ''
        : p.basenameWithoutExtension(processPath);
    if (processName.isEmpty || _ignoredProcesses.contains(processName.toLowerCase())) {
      return null;
    }

    return OpenAppWindow(
      handle: hwnd.address,
      title: title,
      processName: processName,
      processPath: processPath,
      isForeground: hwnd.address == foreground.address,
      isMinimized: minimized,
    );
  }

  bool _isCloaked(HWND hwnd) {
    final cloaked = calloc<Uint32>();
    try {
      DwmGetWindowAttribute(hwnd, DWMWA_CLOAKED, cloaked, sizeOf<Uint32>());
      return cloaked.value != 0;
    } catch (_) {
      return false;
    } finally {
      calloc.free(cloaked);
    }
  }

  bool _hasUsableSize(HWND hwnd) {
    final rect = calloc<RECT>();
    try {
      if (!GetWindowRect(hwnd, rect).value) return false;
      final width = rect.ref.right - rect.ref.left;
      final height = rect.ref.bottom - rect.ref.top;
      return width >= 80 && height >= 40;
    } finally {
      calloc.free(rect);
    }
  }

  String _windowTitle(HWND hwnd) {
    final length = GetWindowTextLength(hwnd).value;
    if (length <= 0) return '';
    final buffer = calloc<Uint16>(length + 1).cast<Utf16>();
    try {
      GetWindowText(hwnd, PWSTR(buffer), length + 1);
      return buffer.toDartString().trim();
    } finally {
      calloc.free(buffer);
    }
  }

  String _processPath(int pid) {
    final handle = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, false, pid).value;
    if (!handle.isValid) return '';
    final size = calloc<Uint32>()..value = 1024;
    final buffer = calloc<Uint16>(1024).cast<Utf16>();
    try {
      final ok = QueryFullProcessImageName(
        handle,
        PROCESS_NAME_WIN32,
        PWSTR(buffer),
        size,
      ).value;
      if (!ok) return '';
      return buffer.toDartString();
    } finally {
      calloc.free(size);
      calloc.free(buffer);
      handle.close();
    }
  }

  List<OpenAppWindow> _linuxOpenApps() {
    try {
      final result = Process.runSync('wmctrl', const ['-lp']);
      if (result.exitCode != 0) return const [];
      final apps = <OpenAppWindow>[];
      for (final line in result.stdout.toString().split('\n')) {
        final parts = line.trim().split(RegExp(r'\s+'));
        if (parts.length < 5) continue;
        final handle = int.tryParse(parts[0].replaceFirst('0x', ''), radix: 16) ?? 0;
        final title = parts.sublist(4).join(' ').trim();
        if (title.isEmpty || _ignoredTitles.contains(title)) continue;
        apps.add(
          OpenAppWindow(
            handle: handle,
            title: title,
            processName: 'App',
            processPath: '',
            isForeground: false,
            isMinimized: false,
          ),
        );
      }
      return apps;
    } catch (_) {
      return const [];
    }
  }

  static const _ignoredTitles = {
    'Program Manager',
    'Windows Input Experience',
    'Microsoft Text Input Application',
    'Distant Eye',
  };

  static const _ignoredProcesses = {
    'distant_eye',
    'textinputhost',
    'searchhost',
    'shellexperiencehost',
    'startmenuexperiencehost',
    'lockapp',
  };
}
