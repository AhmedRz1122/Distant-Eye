import 'package:local_notifier/local_notifier.dart';

class NotificationService {
  bool _ready = false;

  Future<void> init() async {
    try {
      await localNotifier.setup(
        appName: 'Distant Eye',
        shortcutPolicy: ShortcutPolicy.requireCreate,
      );
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  Future<void> show(String title, String body) async {
    if (!_ready) return;
    try {
      final notification = LocalNotification(title: title, body: body);
      await notification.show();
    } catch (_) {
      // In-app banners still cover the reminder if the OS blocks toasts.
    }
  }
}
