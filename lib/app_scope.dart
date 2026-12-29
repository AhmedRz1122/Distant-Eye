import 'package:flutter/widgets.dart';

import 'services/desktop_shell.dart';
import 'services/startup_service.dart';
import 'services/timer_engine.dart';

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.engine,
    required this.shell,
    required this.startup,
    required super.child,
  });

  final TimerEngine engine;
  final DesktopShell shell;
  final StartupService startup;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      engine != oldWidget.engine || shell != oldWidget.shell;
}
