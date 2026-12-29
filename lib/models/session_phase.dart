enum SessionPhase {
  idle,
  working,
  paused,
  away,
  preBreak,
  distanceCheck,
  shortBreak,
  longBreak,
}

enum ReminderKind { blink, posture, glasses, contacts, preBreak }

class ActiveReminder {
  const ActiveReminder({
    required this.kind,
    required this.title,
    required this.body,
  });

  final ReminderKind kind;
  final String title;
  final String body;
}
