import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/daily_stats.dart';
import '../../models/session_phase.dart';
import '../../models/user_profile.dart';
import '../../services/idle_monitor.dart';
import '../../services/notification_service.dart';
import '../../services/storage_service.dart';
import 'session_event.dart';
import 'session_state.dart';

class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc({
    required this._storage,
    required this._notifications,
    required this._idleMonitor,
  }) : super(SessionState.initial()) {
    on<SessionLoaded>(_onLoaded);
    on<SessionStarted>(_onStarted);
    on<SessionPaused>(_onPaused);
    on<SessionResumed>(_onResumed);
    on<SessionPracticeBreakStarted>(_onPracticeBreak);
    on<SessionDistanceConfirmed>(_onDistanceConfirmed);
    on<SessionBreakSkipped>(_onBreakSkipped);
    on<SessionReminderDismissed>(_onReminderDismissed);
    on<SessionProfileUpdated>(_onProfileUpdated);
    on<SessionTicked>(_onTick);
    on<SessionIdleChecked>(_onIdle);
  }

  final StorageService _storage;
  final NotificationService _notifications;
  final IdleMonitor _idleMonitor;

  Timer? _ticker;
  Timer? _idleTicker;
  int _persistCountdown = 15;

  Future<void> load() async {
    add(const SessionLoaded());
    await stream.firstWhere((state) => state.loaded);
  }

  Future<void> _onLoaded(SessionLoaded event, Emitter<SessionState> emit) async {
    final profile = await _storage.loadProfile();
    final stats = await _storage.loadStats();
    emit(
      state.copyWith(
        loaded: true,
        profile: profile,
        stats: stats,
        workRemaining: profile.workIntervalSeconds,
        breakRemaining: profile.effectiveShortBreakSeconds,
        blinkCountdown: profile.blinkIntervalSeconds,
        postureCountdown: profile.postureIntervalSeconds,
      ),
    );
  }

  void _onStarted(SessionStarted event, Emitter<SessionState> emit) {
    if (state.phase == SessionPhase.working || state.isBreakPhase) return;
    _ensureTickers();
    emit(state.copyWith(phase: SessionPhase.working));
  }

  void _onPaused(SessionPaused event, Emitter<SessionState> emit) {
    if (state.phase != SessionPhase.working &&
        state.phase != SessionPhase.preBreak) {
      return;
    }
    emit(state.copyWith(phase: SessionPhase.paused));
  }

  void _onResumed(SessionResumed event, Emitter<SessionState> emit) {
    if (state.phase != SessionPhase.paused && state.phase != SessionPhase.away) {
      return;
    }
    emit(state.copyWith(phase: SessionPhase.working));
  }

  void _onPracticeBreak(
    SessionPracticeBreakStarted event,
    Emitter<SessionState> emit,
  ) {
    _beginDistanceCheck(emit, longBreak: false);
  }

  void _onDistanceConfirmed(
    SessionDistanceConfirmed event,
    Emitter<SessionState> emit,
  ) {
    if (state.phase != SessionPhase.distanceCheck) return;
    final stats = _mutateToday(
      state.stats,
      (day) => day.copyWith(
        verificationsCompleted: day.verificationsCompleted + 1,
      ),
    );
    emit(
      state.copyWith(
        stats: stats,
        distanceConfirmed: true,
        phase: state.breakIsLong ? SessionPhase.longBreak : SessionPhase.shortBreak,
        breakRemaining: state.breakIsLong
            ? state.profile.longBreakSeconds
            : state.profile.effectiveShortBreakSeconds,
      ),
    );
  }

  Future<void> _onBreakSkipped(
    SessionBreakSkipped event,
    Emitter<SessionState> emit,
  ) async {
    if (!state.isBreakPhase) return;
    final stats = _mutateToday(
      state.stats,
      (day) => day.copyWith(breaksSkipped: day.breaksSkipped + 1),
    );
    emit(state.copyWith(stats: stats));
    await _notifications.show(
      'Break skipped',
      'Looking 20 feet away is what makes the rest count. The next interval is starting.',
    );
    await _finishBreak(emit, completed: false);
  }

  void _onReminderDismissed(
    SessionReminderDismissed event,
    Emitter<SessionState> emit,
  ) {
    emit(state.copyWith(clearReminder: true));
  }

  Future<void> _onProfileUpdated(
    SessionProfileUpdated event,
    Emitter<SessionState> emit,
  ) async {
    await _storage.saveProfile(event.profile);
    var next = state.copyWith(profile: event.profile);
    if (state.phase == SessionPhase.idle) {
      next = next.copyWith(
        workRemaining: event.profile.workIntervalSeconds,
        breakRemaining: event.profile.effectiveShortBreakSeconds,
        blinkCountdown: event.profile.blinkIntervalSeconds,
        postureCountdown: event.profile.postureIntervalSeconds,
      );
    }
    emit(next);
  }

  Future<void> _onIdle(
    SessionIdleChecked event,
    Emitter<SessionState> emit,
  ) async {
    if (!state.profile.smartPause) return;
    if (state.phase != SessionPhase.working &&
        state.phase != SessionPhase.preBreak &&
        state.phase != SessionPhase.away) {
      return;
    }
    final idle = await _idleMonitor.idleTime();
    if (idle >= const Duration(minutes: 5) &&
        (state.phase == SessionPhase.working ||
            state.phase == SessionPhase.preBreak ||
            state.phase == SessionPhase.away)) {
      emit(
        state.copyWith(
          workRemaining: state.profile.workIntervalSeconds,
          continuousWorkSeconds: 0,
          blinkCountdown: state.profile.blinkIntervalSeconds,
          phase: SessionPhase.away,
        ),
      );
      return;
    }
    if (idle >= const Duration(seconds: 60) &&
        (state.phase == SessionPhase.working ||
            state.phase == SessionPhase.preBreak)) {
      emit(state.copyWith(phase: SessionPhase.away));
      return;
    }
    if (idle < const Duration(seconds: 8) && state.phase == SessionPhase.away) {
      emit(state.copyWith(phase: SessionPhase.working));
    }
  }

  Future<void> _onTick(SessionTicked event, Emitter<SessionState> emit) async {
    if (state.phase == SessionPhase.away || state.phase == SessionPhase.paused) {
      emit(
        state.copyWith(
          stats: _mutateToday(
            state.stats,
            (day) => day.copyWith(idleSeconds: day.idleSeconds + 1),
          ),
        ),
      );
      await _maybePersist();
      return;
    }

    if (state.phase == SessionPhase.working ||
        state.phase == SessionPhase.preBreak) {
      var stats = _mutateToday(
        state.stats,
        (day) => day.copyWith(activeSeconds: day.activeSeconds + 1),
      );
      var workRemaining = state.workRemaining - 1;
      var continuousWorkSeconds = state.continuousWorkSeconds + 1;
      var blinkCountdown = state.blinkCountdown - 1;
      var postureCountdown = state.postureCountdown - 1;
      var phase = state.phase;
      ActiveReminder? reminder = state.reminder;

      if (state.profile.blinkReminders && blinkCountdown <= 0) {
        reminder = const ActiveReminder(
          kind: ReminderKind.blink,
          title: 'Blink fully',
          body:
              'Close your eyelids completely a few times. Dry eyes build up during screen work.',
        );
        unawaited(_notifications.show(reminder.title, reminder.body));
        blinkCountdown = state.profile.blinkIntervalSeconds;
      }

      if (state.profile.postureReminders && postureCountdown <= 0) {
        reminder = _postureReminder();
        unawaited(_notifications.show(reminder.title, reminder.body));
        postureCountdown = state.profile.postureIntervalSeconds;
      }

      if (workRemaining == 10 && phase == SessionPhase.working) {
        phase = SessionPhase.preBreak;
        reminder = const ActiveReminder(
          kind: ReminderKind.preBreak,
          title: 'Break in 10 seconds',
          body:
              'Look up from the screen. The next rest needs a 20-foot distance check.',
        );
        unawaited(_notifications.show(reminder.title, reminder.body));
      }

      emit(
        state.copyWith(
          stats: stats,
          workRemaining: workRemaining,
          continuousWorkSeconds: continuousWorkSeconds,
          blinkCountdown: blinkCountdown,
          postureCountdown: postureCountdown,
          phase: phase,
          reminder: reminder,
        ),
      );

      if (workRemaining <= 0) {
        final longBreak =
            continuousWorkSeconds >= state.profile.longBreakAfterSeconds;
        _beginDistanceCheck(emit, longBreak: longBreak);
      }
      await _maybePersist();
      return;
    }

    if (state.phase == SessionPhase.shortBreak ||
        state.phase == SessionPhase.longBreak) {
      final breakRemaining = state.breakRemaining - 1;
      if (breakRemaining <= 0) {
        await _finishBreak(emit, completed: true);
      } else {
        emit(state.copyWith(breakRemaining: breakRemaining));
      }
    }
  }

  ActiveReminder _postureReminder() {
    if (state.profile.eyewear == Eyewear.progressive) {
      return const ActiveReminder(
        kind: ReminderKind.glasses,
        title: 'Progressive lens posture',
        body:
            'Keep the screen at eye level or slightly below. Do not tilt your head up or look through the bottom of the lens.',
      );
    }
    if (state.profile.eyewear == Eyewear.contacts) {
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

  void _beginDistanceCheck(Emitter<SessionState> emit, {required bool longBreak}) {
    _ensureTickers();
    emit(
      state.copyWith(
        breakIsLong: longBreak,
        pendingLongBreak: longBreak,
        distanceConfirmed: false,
        phase: SessionPhase.distanceCheck,
        clearReminder: true,
        stats: _mutateToday(
          state.stats,
          (day) => day.copyWith(
            remindersTriggered: day.remindersTriggered + 1,
          ),
        ),
      ),
    );
    unawaited(
      _notifications.show(
        longBreak ? 'Extended break' : 'Look 20 feet away',
        'Confirm you are looking at an object about 6 meters away before the countdown starts.',
      ),
    );
  }

  Future<void> _finishBreak(
    Emitter<SessionState> emit, {
    required bool completed,
  }) async {
    var stats = state.stats;
    if (completed) {
      stats = _mutateToday(
        stats,
        (day) => day.copyWith(
          breaksCompleted: day.breaksCompleted + 1,
          longBreaksCompleted:
              day.longBreaksCompleted + (state.breakIsLong ? 1 : 0),
        ),
      );
      unawaited(
        _notifications.show(
          'Break complete',
          'Your eyes had a verified distance rest. The next work interval is starting.',
        ),
      );
    }
    emit(
      state.copyWith(
        stats: stats,
        continuousWorkSeconds:
            state.breakIsLong ? 0 : state.continuousWorkSeconds,
        pendingLongBreak: false,
        distanceConfirmed: false,
        breakIsLong: false,
        workRemaining: state.profile.workIntervalSeconds,
        breakRemaining: state.profile.effectiveShortBreakSeconds,
        blinkCountdown: state.profile.blinkIntervalSeconds,
        postureCountdown: state.profile.postureIntervalSeconds,
        phase: SessionPhase.working,
      ),
    );
    await _storage.saveStats(state.stats);
  }

  void _ensureTickers() {
    _ticker ??= Timer.periodic(
      const Duration(seconds: 1),
      (_) => add(const SessionTicked()),
    );
    _idleTicker ??= Timer.periodic(
      const Duration(seconds: 2),
      (_) => add(const SessionIdleChecked()),
    );
  }

  Map<String, DailyStats> _mutateToday(
    Map<String, DailyStats> stats,
    DailyStats Function(DailyStats day) update,
  ) {
    final key = DailyStats.keyFor(DateTime.now());
    final current = stats[key] ?? DailyStats(dayKey: key);
    return {...stats, key: update(current)};
  }

  Future<void> _maybePersist() async {
    _persistCountdown -= 1;
    if (_persistCountdown <= 0) {
      _persistCountdown = 15;
      await _storage.saveStats(state.stats);
    }
  }

  @override
  Future<void> close() async {
    _ticker?.cancel();
    _idleTicker?.cancel();
    await _storage.saveStats(state.stats);
    return super.close();
  }
}
