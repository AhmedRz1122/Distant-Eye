import '../../models/user_profile.dart';

sealed class SessionEvent {
  const SessionEvent();
}

final class SessionLoaded extends SessionEvent {
  const SessionLoaded();
}

final class SessionStarted extends SessionEvent {
  const SessionStarted();
}

final class SessionPaused extends SessionEvent {
  const SessionPaused();
}

final class SessionResumed extends SessionEvent {
  const SessionResumed();
}

final class SessionPracticeBreakStarted extends SessionEvent {
  const SessionPracticeBreakStarted();
}

final class SessionDistanceConfirmed extends SessionEvent {
  const SessionDistanceConfirmed();
}

final class SessionBreakSkipped extends SessionEvent {
  const SessionBreakSkipped();
}

final class SessionReminderDismissed extends SessionEvent {
  const SessionReminderDismissed();
}

final class SessionProfileUpdated extends SessionEvent {
  const SessionProfileUpdated(this.profile);

  final UserProfile profile;
}

final class SessionTicked extends SessionEvent {
  const SessionTicked();
}

final class SessionIdleChecked extends SessionEvent {
  const SessionIdleChecked();
}
