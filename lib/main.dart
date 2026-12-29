import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'app_scope.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/desktop_shell.dart';
import 'services/idle_monitor.dart';
import 'services/notification_service.dart';
import 'services/startup_service.dart';
import 'services/storage_service.dart';
import 'services/timer_engine.dart';
import 'theme/app_theme.dart';
import 'widgets/window_dock.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = StorageService();
  final notifications = NotificationService();
  final engine = TimerEngine(
    storage: storage,
    notifications: notifications,
    idleMonitor: IdleMonitor(),
  );
  final shell = DesktopShell();
  final startup = StartupService();

  await notifications.init();
  await engine.load();
  if (engine.profile.launchAtLogin) {
    await startup.setEnabled(true);
  }

  runApp(
    DistantEyeApp(
      engine: engine,
      shell: shell,
      startup: startup,
    ),
  );
}

class DistantEyeApp extends StatefulWidget {
  const DistantEyeApp({
    super.key,
    required this.engine,
    required this.shell,
    required this.startup,
  });

  final TimerEngine engine;
  final DesktopShell shell;
  final StartupService startup;

  @override
  State<DistantEyeApp> createState() => _DistantEyeAppState();
}

class _DistantEyeAppState extends State<DistantEyeApp> {
  late bool _onboarded = widget.engine.profile.onboardingComplete;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (Platform.isWindows || Platform.isLinux) {
        widget.shell.onStartBreak = widget.engine.startPracticeBreak;
        widget.shell.onQuit = widget.shell.quit;
        await widget.shell.init();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      engine: widget.engine,
      shell: widget.shell,
      startup: widget.startup,
      child: MaterialApp(
        title: 'Distant Eye',
        debugShowCheckedModeBanner: false,
        theme: buildDarkTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: ThemeMode.dark,
        home: Material(
          color: AppColors.background,
          child: DesktopChrome(
            child: _onboarded
                ? const HomeShell()
                : OnboardingScreen(
                    onFinished: () => setState(() => _onboarded = true),
                  ),
          ),
        ),
      ),
    );
  }
}
