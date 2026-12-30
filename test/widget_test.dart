import 'package:distant_eye/bloc/session/session_bloc.dart';
import 'package:distant_eye/bloc/session/session_event.dart';
import 'package:distant_eye/models/open_app_window.dart';
import 'package:distant_eye/models/session_phase.dart';
import 'package:distant_eye/models/user_profile.dart';
import 'package:distant_eye/screens/splash_screen.dart';
import 'package:distant_eye/services/idle_monitor.dart';
import 'package:distant_eye/services/notification_service.dart';
import 'package:distant_eye/services/storage_service.dart';
import 'package:distant_eye/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('spectacle wearers get a 15-minute interval', () {
    const profile = UserProfile(
      eyewear: Eyewear.myopiaGlasses,
      correction: CorrectionStatus.fullyCorrected,
    );
    expect(profile.workIntervalSeconds, 15 * 60);
  });

  test('uncorrected vision gets a 12-minute interval', () {
    const profile = UserProfile(
      eyewear: Eyewear.none,
      correction: CorrectionStatus.uncertain,
    );
    expect(profile.workIntervalSeconds, 12 * 60);
    expect(profile.blinkIntervalSeconds, 5 * 60);
  });

  test('users without glasses keep the 20-minute interval', () {
    const profile = UserProfile(
      eyewear: Eyewear.none,
      correction: CorrectionStatus.fullyCorrected,
    );
    expect(profile.workIntervalSeconds, 20 * 60);
  });

  test('open app tiles prefer the window title', () {
    const app = OpenAppWindow(
      handle: 1,
      title: 'Notes',
      processName: 'notepad',
      processPath: r'C:\Windows\notepad.exe',
      isForeground: true,
      isMinimized: false,
    );
    expect(app.displayName, 'Notes');
    expect(app.processPath.endsWith('notepad.exe'), isTrue);
  });

  test('session bloc starts and pauses monitoring', () async {
    SharedPreferences.setMockInitialValues({});
    final bloc = SessionBloc(
      storage: StorageService(),
      notifications: NotificationService(),
      idleMonitor: IdleMonitor(),
    );
    await bloc.load();
    expect(bloc.state.phase, SessionPhase.idle);

    bloc.add(const SessionStarted());
    await bloc.stream.firstWhere((state) => state.phase == SessionPhase.working);
    expect(bloc.state.phase, SessionPhase.working);

    bloc.add(const SessionPaused());
    await bloc.stream.firstWhere((state) => state.phase == SessionPhase.paused);
    expect(bloc.state.phase, SessionPhase.paused);

    await bloc.close();
  });

  testWidgets('splash screen shows the Distant Eye logo and name', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildDarkTheme(),
        home: const SplashScreen(),
      ),
    );
    expect(find.text('Distant Eye'), findsOneWidget);
    expect(find.text('Look farther. Rest your eyes.'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });
}
