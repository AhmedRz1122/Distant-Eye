import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'bloc/open_apps/open_apps_cubit.dart';
import 'bloc/session/session_bloc.dart';
import 'bloc/session/session_event.dart';
import 'bloc/session/session_state.dart';
import 'di/injection.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'services/desktop_shell.dart';
import 'services/notification_service.dart';
import 'services/shortcut_service.dart';
import 'services/startup_service.dart';
import 'theme/app_theme.dart';
import 'widgets/window_dock.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  final notifications = getIt<NotificationService>();
  final session = getIt<SessionBloc>();
  final startup = getIt<StartupService>();

  await notifications.init();
  await session.load();
  if (session.state.profile.launchAtLogin) {
    await startup.setEnabled(true);
  }
  await _precacheLogo();

  runApp(const DistantEyeApp());
  if (Platform.isWindows || Platform.isLinux) {
    unawaited(getIt<ShortcutService>().ensureShortcuts());
  }
}

class DistantEyeApp extends StatefulWidget {
  const DistantEyeApp({super.key});

  @override
  State<DistantEyeApp> createState() => _DistantEyeAppState();
}

class _DistantEyeAppState extends State<DistantEyeApp> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    unawaited(_boot());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (Platform.isWindows || Platform.isLinux) {
        final shell = getIt<DesktopShell>();
        final session = getIt<SessionBloc>();
        shell.onStartBreak =
            () => session.add(const SessionPracticeBreakStarted());
        shell.onQuit = shell.quit;
        await shell.init();
        WidgetsBinding.instance.scheduleFrame();
      }
    });
  }

  Future<void> _boot() async {
    await Future<void>.delayed(const Duration(milliseconds: 1800));
    if (mounted) {
      setState(() => _ready = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<SessionBloc>()),
        BlocProvider(create: (_) => getIt<OpenAppsCubit>()),
      ],
      child: MaterialApp(
        title: 'Distant Eye',
        debugShowCheckedModeBanner: false,
        theme: buildDarkTheme(),
        darkTheme: buildDarkTheme(),
        themeMode: ThemeMode.dark,
        home: Material(
          color: AppColors.background,
          child: DesktopChrome(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: _ready
                  ? BlocBuilder<SessionBloc, SessionState>(
                      key: const ValueKey('app'),
                      buildWhen: (previous, current) =>
                          previous.profile.onboardingComplete !=
                          current.profile.onboardingComplete,
                      builder: (context, state) {
                        return state.profile.onboardingComplete
                            ? const HomeShell()
                            : const OnboardingScreen();
                      },
                    )
                  : const SplashScreen(key: ValueKey('splash')),
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _precacheLogo() async {
  const provider = AssetImage('assets/icons/app_icon.png');
  final stream = provider.resolve(ImageConfiguration.empty);
  final done = Completer<void>();
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (image, synchronousCall) {
      stream.removeListener(listener);
      if (!done.isCompleted) {
        done.complete();
      }
    },
    onError: (error, stackTrace) {
      stream.removeListener(listener);
      if (!done.isCompleted) {
        done.complete();
      }
    },
  );
  stream.addListener(listener);
  await done.future.timeout(
    const Duration(seconds: 2),
    onTimeout: () {},
  );
}
