class DailyStats {
  const DailyStats({
    required this.dayKey,
    this.activeSeconds = 0,
    this.idleSeconds = 0,
    this.breaksCompleted = 0,
    this.breaksSkipped = 0,
    this.verificationsCompleted = 0,
    this.remindersTriggered = 0,
    this.longBreaksCompleted = 0,
  });

  final String dayKey;
  final int activeSeconds;
  final int idleSeconds;
  final int breaksCompleted;
  final int breaksSkipped;
  final int verificationsCompleted;
  final int remindersTriggered;
  final int longBreaksCompleted;

  int get remindersOrBreaks => breaksCompleted + breaksSkipped;

  double get complianceRate {
    if (remindersOrBreaks == 0) return 1;
    return verificationsCompleted / remindersOrBreaks;
  }

  DailyStats copyWith({
    int? activeSeconds,
    int? idleSeconds,
    int? breaksCompleted,
    int? breaksSkipped,
    int? verificationsCompleted,
    int? remindersTriggered,
    int? longBreaksCompleted,
  }) {
    return DailyStats(
      dayKey: dayKey,
      activeSeconds: activeSeconds ?? this.activeSeconds,
      idleSeconds: idleSeconds ?? this.idleSeconds,
      breaksCompleted: breaksCompleted ?? this.breaksCompleted,
      breaksSkipped: breaksSkipped ?? this.breaksSkipped,
      verificationsCompleted:
          verificationsCompleted ?? this.verificationsCompleted,
      remindersTriggered: remindersTriggered ?? this.remindersTriggered,
      longBreaksCompleted: longBreaksCompleted ?? this.longBreaksCompleted,
    );
  }

  Map<String, Object> toJson() => {
        'dayKey': dayKey,
        'activeSeconds': activeSeconds,
        'idleSeconds': idleSeconds,
        'breaksCompleted': breaksCompleted,
        'breaksSkipped': breaksSkipped,
        'verificationsCompleted': verificationsCompleted,
        'remindersTriggered': remindersTriggered,
        'longBreaksCompleted': longBreaksCompleted,
      };

  factory DailyStats.fromJson(Map<String, dynamic> json) {
    return DailyStats(
      dayKey: json['dayKey'] as String,
      activeSeconds: json['activeSeconds'] as int? ?? 0,
      idleSeconds: json['idleSeconds'] as int? ?? 0,
      breaksCompleted: json['breaksCompleted'] as int? ?? 0,
      breaksSkipped: json['breaksSkipped'] as int? ?? 0,
      verificationsCompleted: json['verificationsCompleted'] as int? ?? 0,
      remindersTriggered: json['remindersTriggered'] as int? ?? 0,
      longBreaksCompleted: json['longBreaksCompleted'] as int? ?? 0,
    );
  }

  static String keyFor(DateTime time) {
    final local = time.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }
}
