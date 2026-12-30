import 'dart:io';

import 'package:path/path.dart' as p;

class ShortcutService {
  static const appName = 'Distant Eye';

  Future<bool> desktopShortcutExists() async {
    final path = await desktopShortcutPath();
    if (path == null) return false;
    return File(path).exists();
  }

  Future<String?> desktopShortcutPath() async {
    if (Platform.isWindows) {
      final desktop = await _windowsDesktopDirectory();
      if (desktop == null) return null;
      return p.join(desktop, '$appName.lnk');
    }
    if (Platform.isLinux) {
      final home = Platform.environment['HOME'];
      if (home == null) return null;
      final desktop = Directory(p.join(home, 'Desktop'));
      if (desktop.existsSync()) {
        return p.join(desktop.path, 'distant-eye.desktop');
      }
      return p.join(home, '.local', 'share', 'applications', 'distant-eye.desktop');
    }
    return null;
  }

  Future<void> ensureShortcuts() async {
    await createDesktopShortcut();
    await createStartMenuShortcut();
  }

  Future<void> createDesktopShortcut() async {
    if (Platform.isWindows) {
      final desktop = await _windowsDesktopDirectory();
      if (desktop == null) return;
      await _writeWindowsShortcut(p.join(desktop, '$appName.lnk'));
      return;
    }
    if (Platform.isLinux) {
      await _writeLinuxDesktopEntry(await desktopShortcutPath());
    }
  }

  Future<void> createStartMenuShortcut() async {
    if (Platform.isWindows) {
      final programs = Platform.environment['APPDATA'];
      if (programs == null) return;
      final folder = p.join(
        programs,
        'Microsoft',
        'Windows',
        'Start Menu',
        'Programs',
      );
      await Directory(folder).create(recursive: true);
      await _writeWindowsShortcut(p.join(folder, '$appName.lnk'));
      return;
    }
    if (Platform.isLinux) {
      final home = Platform.environment['HOME'];
      if (home == null) return;
      final folder = Directory(p.join(home, '.local', 'share', 'applications'));
      await folder.create(recursive: true);
      await _writeLinuxDesktopEntry(p.join(folder.path, 'distant-eye.desktop'));
    }
  }

  Future<void> removeShortcuts() async {
    final desktop = await desktopShortcutPath();
    if (desktop != null) {
      final file = File(desktop);
      if (file.existsSync()) await file.delete();
    }
    if (Platform.isWindows) {
      final programs = Platform.environment['APPDATA'];
      if (programs == null) return;
      final startMenu = File(
        p.join(
          programs,
          'Microsoft',
          'Windows',
          'Start Menu',
          'Programs',
          '$appName.lnk',
        ),
      );
      if (startMenu.existsSync()) await startMenu.delete();
    }
  }

  Future<void> _writeWindowsShortcut(String shortcutPath) async {
    final exe = Platform.resolvedExecutable;
    final workDir = p.dirname(exe);
    final script = '''
\$shell = New-Object -ComObject WScript.Shell
\$shortcut = \$shell.CreateShortcut(${_psQuote(shortcutPath)})
\$shortcut.TargetPath = ${_psQuote(exe)}
\$shortcut.WorkingDirectory = ${_psQuote(workDir)}
\$shortcut.WindowStyle = 1
\$shortcut.Description = 'Distant Eye'
\$shortcut.IconLocation = ${_psQuote('$exe,0')}
\$shortcut.Save()
''';
    await Process.run(
      'powershell',
      ['-NoProfile', '-NonInteractive', '-Command', script],
    );
  }

  Future<void> _writeLinuxDesktopEntry(String? path) async {
    if (path == null) return;
    final exe = Platform.resolvedExecutable;
    final contents = '''
[Desktop Entry]
Name=Distant Eye
Comment=Desktop eye-care monitor with verified 20-20-20 breaks
Exec=$exe
Icon=distant_eye
Terminal=false
Type=Application
Categories=Utility;
StartupNotify=true
''';
    final file = File(path);
    await file.writeAsString(contents);
    await Process.run('chmod', ['+x', path]);
  }

  Future<String?> _windowsDesktopDirectory() async {
    final result = await Process.run(
      'powershell',
      [
        '-NoProfile',
        '-NonInteractive',
        '-Command',
        "[Environment]::GetFolderPath('Desktop')",
      ],
    );
    final path = result.stdout.toString().trim();
    if (path.isEmpty) return null;
    return path;
  }

  String _psQuote(String value) => "'${value.replaceAll("'", "''")}'";
}
