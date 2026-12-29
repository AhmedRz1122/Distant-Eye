import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/daily_stats.dart';
import '../models/session_phase.dart';
import '../models/user_profile.dart';
import 'idle_monitor.dart';
import 'notification_service.dart';
import 'storage_service.dart';

class TimerEngine extends ChangeNotifier {
  TimerEngine({
    required this.storage,
    required this.notifications,
    required this.idleMonitor,
  });

  final StorageService storage;
  final NotificationService notifications;
  final IdleMonitor idleMonitor;

  UserProfile profile = UserProfile.empty;
  SessionPhase phase = SessionPhase.idle;
  ActiveReminder? reminder;
  Map<String, DailyStats> stats = {};

  int workRemaining = 20 * 60;
  int breakRemaining = 20;
  int continuousWorkSeconds = 0;
  int blinkCountdown = 8 * 60;
  int postureCountdown = 30 * 60;
  bool distanceConfirmed = false;
  bool pendingLongBreak = false;

  Timer? _ticker;
  Timer? _idleTicker;
  int _persistCountdown = 15;
  bool _breakIsLong = false;

  DailyStats get today {
    final key = DailyStats.keyFor(DateTime.now());
    return stats[key] ?? DailyStats(dayKey: key);
  }

  bool get isBreakPhase =>
      phase == SessionPhase.distanceCheck ||
      phase == SessionPhase.shortBreak ||
      phase == SessionPhase.longBreak ||
      phase == SessionPhase.preBreak;

  double get workProgress {
    final total = profile.workIntervalSeconds;
    if (total == 0) return 0;
    return 1 - (workRemaining / total);
  }

  Future<void> load() async {
    profile = await storage.loadProfile();
    stats = await storage.loadStats();
    _resetCountdowns();
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile next) async {
    profile = next;
    await storage.saveProfile(profile);
    if (phase == SessionPhase.idle) {
      _resetCountdowns();
    }
    notifyListeners();
  }

  void start() {
    if (phase == SessionPhase.working || isBreakPhase) return;
    phase = SessionPhase.working;
    _ensureTickers();
    notifyListeners();
  }

  void pause() {
    if (phase != SessionPhase.working && phase != SessionPhase.preBreak) return;
    phase = SessionPhase.paused;
    notifyListeners();
  }

  void resume() {
    if (phase != SessionPhase.paused && phase != SessionPhase.away) return;
    phase = SessionPhase.working;
    notifyListeners();
  }

  void startPracticeBreak() {
    _beginDistanceCheck(longBreak: false);
  }

  void confirmDistance() {
    if (phase != SessionPhase.distanceCheck) return;
    distanceConfirmed = true;
    _mutateToday((day) => day.copyWith(
          verificationsCompleted: day.verificationsCompleted + 1,
        ));
    phase = _breakIsLong ? SessionPhase.longBreak : SessionPhase.shortBreak;
    breakRemaining = _breakIsLong
        ? profile.longBreakSeconds
        : profile.effectiveShortBreakSeconds;
    notifyListeners();
  }

  Future<void> skipBreak() async {
    if (!isBreakPhase) return;
    _mutateToday((day) => day.copyWith(breaksSkipped: day.breaksSkipped + 1));
    await notifications.show(
      'Break skipped',
      'Looking 20 feet away is what makes the rest count. The next interval is starting.',
    );
    _finishBreak(completed: false);
  }

  void dismissReminder() {
    reminder = null;
    notifyListeners();
  }

  void _ensureTickers() {
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    _idleTicker ??= Timer.periodic(const Duration(seconds: 2), (_) => _onIdle());
  }

  Future<void> _onIdle() async {
    if (!profile.smartPause) return;
    if (phase != SessionPhase.working &&
        phase != SessionPhase.preBreak &&
        phase != SessionPhase.away) {
      return;
    }
    final idle = await idleMonitor.idleTime();
    if (idle >= const Duration(minutes: 5) &&
        (phase == SessionPhase.working ||
            phase == SessionPhase.preBreak ||
            phase == SessionPhase.away)) {
      workRemaining = profile.workIntervalSeconds;
      continuousWorkSeconds = 0;
      blinkCountdown = profile.blinkIntervalSeconds;
      phase = SessionPhase.away;
      notifyListeners();
      return;
    }
    if (idle >= const Duration(seconds: 60) &&
        (phase == SessionPhase.working || phase == SessionPhase.preBreak)) {
      phase = SessionPhase.away;
      notifyListeners();
      return;
    }
    if (idle < const Duration(seconds: 8) && phase == SessionPhase.away) {
      phase = SessionPhase.working;
      notifyListeners();
    }
  }

  void _onTick() {
    if (phase == SessionPhase.away || phase == SessionPhase.paused) {
      _mutateToday((day) => day.copyWith(idleSeconds: day.idleSeconds + 1));
      _maybePersist();
      notifyListeners();
      return;
    }

    if (phase == SessionPhase.working || phase == SessionPhase.preBreak) {
      _mutateToday((day) => day.copyWith(activeSeconds: day.activeSeconds + 1));
      workRemaining -= 1;
      continuousWorkSeconds += 1;
      blinkCountdown -= 1;
      postureCountdown -= 1;

      if (profile.blinkReminders && blinkCountdown <= 0) {
        _emitReminder(
          const ActiveReminder(
            kind: ReminderKind.blink,
            title: 'Blink fully',
            body: 'Close your eyelids completely a few times. Dry eyes build up during screen work.',
          ),
        );
        blinkCountdown = profile.blinkIntervalSeconds;
      }

      if (profile.postureReminders && postureCountdown <= 0) {
        _emitReminder(_postureReminder());
        postureCountdown = profile.postureIntervalSeconds;
      }

      if (workRemaining == 10 && phase == SessionPhase.working) {
        phase = SessionPhase.preBreak;
        _emitReminder(
          const ActiveReminder(
            kind: ReminderKind.preBreak,
            title: 'Break in 10 seconds',
            body: 'Look up from the screen. The next rest needs a 20-foot distance check.',
          ),
        );
      }

      if (workRemaining <= 0) {
        final longBreak =
            continuousWorkSeconds >= profile.longBreakAfterSeconds;
        _beginDistanceCheck(longBreak: longBreak);
      }
      _maybePersist();
      notifyListeners();
      return;
    }

    if (phase == SessionPhase.shortBreak || phase == SessionPhase.longBreak) {
      breakRemaining -= 1;
      if (breakRemaining <= 0) {
        _finishBreak(completed: true);
      } else {
        notifyListeners();
      }
    }
  }

  ActiveReminder _postureReminder() {
    if (profile.eyewear == Eyewear.progressive) {
      return const ActiveReminder(
        kind: ReminderKind.glasses,
        title: 'Progressive lens posture',
        body:
            'Keep the screen at eye level or slightly below. Do not tilt your head up or look through the bottom of the lens.',
      );
    }
    if (profile.eyewear == Eyewear.contacts) {
      return const ActiveReminder(
        kind: ReminderKind.contacts,
        title: 'Contact lens comfort',
        body:
            'Consider switching to glasses during prolonged screen work. Blink fully and keep the screen at least 50 cm away.',
      );
    }
    return const ActiveReminder(
      kind: ReminderKind.posture,
      title: 'Screen posture',
      body:
          'Keep the screen at eye level or slightly below, and sit at least 50 cm from a computer display.',
    );
  }

  void _beginDistanceCheck({required bool longBreak}) {
    _breakIsLong = longBreak;
    pendingLongBreak = longBreak;
    distanceConfirmed = false;
    phase = SessionPhase.distanceCheck;
    reminder = null;
    _mutateToday((day) => day.copyWith(
          remindersTriggered: day.remindersTriggered + 1,
        ));
    notifications.show(
      longBreak ? 'Extended break' : 'Look 20 feet away',
      'Confirm you are looking at an object about 6 meters away before the countdown starts.',
    );
    notifyListeners();
  }

  void _finishBreak({required bool completed}) {
    if (completed) {
      _mutateToday((day) => day.copyWith(
            breaksCompleted: day.breaksCompleted + 1,
            longBreaksCompleted:
                day.longBreaksCompleted + (_breakIsLong ? 1 : 0),
          ));
      notifications.show(
        'Break complete',
        'Your eyes had a verified distance rest. The next work interval is starting.',
      );
    }
    if (_breakIsLong) {
      continuousWorkSeconds = 0;
    }
    pendingLongBreak = false;
    distanceConfirmed = false;
    _resetCountdowns();
    phase = SessionPhase.working;
    _persist();
    notifyListeners();
  }

  void _resetCountdowns() {
    workRemaining = profile.workIntervalSeconds;
    breakRemaining = profile.effectiveShortBreakSeconds;
    blinkCountdown = profile.blinkIntervalSeconds;
    postureCountdown = profile.postureIntervalSeconds;
  }

  void _emitReminder(ActiveReminder next) {
    reminder = next;
    notifications.show(next.title, next.body);
  }

  void _mutateToday(DailyStats Function(DailyStats day) update) {
    final key = DailyStats.keyFor(DateTime.now());
    final current = stats[key] ?? DailyStats(dayKey: key);
    stats = {...stats, key: update(current)};
  }

  void _maybePersist() {
    _persistCountdown -= 1;
    if (_persistCountdown <= 0) {
      _persistCountdown = 15;
      _persist();
    }
  }

  Future<void> _persist() => storage.saveStats(stats);

  @override
  void dispose() {
    _ticker?.cancel();
    _idleTicker?.cancel();
    _persist();
    super.dispose();
  }
}
