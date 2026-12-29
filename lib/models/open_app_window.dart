class OpenAppWindow {
  const OpenAppWindow({
    required this.handle,
    required this.title,
    required this.processName,
    required this.processPath,
    required this.isForeground,
    required this.isMinimized,
  });

  final int handle;
  final String title;
  final String processName;
  final String processPath;
  final bool isForeground;
  final bool isMinimized;

  String get displayName {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return processName;
    return trimmed;
  }
}
