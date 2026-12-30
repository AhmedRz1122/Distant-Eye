import 'package:equatable/equatable.dart';

import '../../models/daily_stats.dart';
import '../../models/session_phase.dart';
import '../../models/user_profile.dart';

class SessionState extends Equatable {
  const SessionState({
    required this.loaded,
    required this.profile,
    required this.phase,
    required this.stats,
    required this.workRemaining,
    required this.breakRemaining,
    required this.continuousWorkSeconds,
    required this.blinkCountdown,
    required this.postureCountdown,
    required this.distanceConfirmed,
    required this.pendingLongBreak,
    required this.breakIsLong,
    this.reminder,
  });

  factory SessionState.initial() {
    return const SessionState(
      loaded: false,
      profile: UserProfile.empty,
      phase: SessionPhase.idle,
      stats: {},
      workRemaining: 20 * 60,
      breakRemaining: 20,
      continuousWorkSeconds: 0,
      blinkCountdown: 8 * 60,
      postureCountdown: 30 * 60,
      distanceConfirmed: false,
      pendingLongBreak: false,
      breakIsLong: false,
    );
  }

  final bool loaded;
  final UserProfile profile;
  final SessionPhase phase;
  final ActiveReminder? reminder;
  final Map<String, DailyStats> stats;
  final int workRemaining;
  final int breakRemaining;
  final int continuousWorkSeconds;
  final int blinkCountdown;
  final int postureCountdown;
  final bool distanceConfirmed;
  final bool pendingLongBreak;
  final bool breakIsLong;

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

  SessionState copyWith({
    bool? loaded,
    UserProfile? profile,
    SessionPhase? phase,
    ActiveReminder? reminder,
    bool clearReminder = false,
    Map<String, DailyStats>? stats,
    int? workRemaining,
    int? breakRemaining,
    int? continuousWorkSeconds,
    int? blinkCountdown,
    int? postureCountdown,
    bool? distanceConfirmed,
    bool? pendingLongBreak,
    bool? breakIsLong,
  }) {
    return SessionState(
      loaded: loaded ?? this.loaded,
      profile: profile ?? this.profile,
      phase: phase ?? this.phase,
      reminder: clearReminder ? null : reminder ?? this.reminder,
      stats: stats ?? this.stats,
      workRemaining: workRemaining ?? this.workRemaining,
      breakRemaining: breakRemaining ?? this.breakRemaining,
      continuousWorkSeconds:
          continuousWorkSeconds ?? this.continuousWorkSeconds,
      blinkCountdown: blinkCountdown ?? this.blinkCountdown,
      postureCountdown: postureCountdown ?? this.postureCountdown,
      distanceConfirmed: distanceConfirmed ?? this.distanceConfirmed,
      pendingLongBreak: pendingLongBreak ?? this.pendingLongBreak,
      breakIsLong: breakIsLong ?? this.breakIsLong,
    );
  }

  @override
  List<Object?> get props => [
        loaded,
        profile,
        phase,
        reminder,
        stats,
        workRemaining,
        breakRemaining,
        continuousWorkSeconds,
        blinkCountdown,
        postureCountdown,
        distanceConfirmed,
        pendingLongBreak,
        breakIsLong,
      ];
}
