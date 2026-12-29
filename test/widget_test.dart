import 'package:distant_eye/models/open_app_window.dart';
import 'package:distant_eye/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
