enum Eyewear {
  none,
  myopiaGlasses,
  progressive,
  contacts,
  protective,
}

enum CorrectionStatus {
  fullyCorrected,
  partiallyCorrected,
  notCorrected,
  uncertain,
}

class UserProfile {
  const UserProfile({
    required this.eyewear,
    required this.correction,
    this.onboardingComplete = false,
    this.practiceMode = false,
    this.shortBreakSeconds = 20,
    this.launchAtLogin = false,
    this.blinkReminders = true,
    this.postureReminders = true,
    this.smartPause = true,
  });

  final Eyewear eyewear;
  final CorrectionStatus correction;
  final bool onboardingComplete;
  final bool practiceMode;
  final int shortBreakSeconds;
  final bool launchAtLogin;
  final bool blinkReminders;
  final bool postureReminders;
  final bool smartPause;

  bool get wearsCorrection => eyewear != Eyewear.none;

  bool get needsStrictBreaks =>
      correction == CorrectionStatus.notCorrected ||
      correction == CorrectionStatus.uncertain;

  int get workIntervalSeconds {
    if (practiceMode) return 30;
    if (needsStrictBreaks) return 12 * 60;
    if (wearsCorrection) return 15 * 60;
    return 20 * 60;
  }

  int get blinkIntervalSeconds {
    if (practiceMode) return 12;
    if (needsStrictBreaks) return 5 * 60;
    return 8 * 60;
  }

  int get postureIntervalSeconds => practiceMode ? 20 : 30 * 60;

  int get longBreakAfterSeconds => practiceMode ? 90 : 2 * 60 * 60;

  int get longBreakSeconds => practiceMode ? 20 : 15 * 60;

  int get effectiveShortBreakSeconds =>
      practiceMode ? 10 : shortBreakSeconds.clamp(20, 30);

  String get intervalReason {
    if (needsStrictBreaks) {
      return 'Uncorrected or uncertain vision uses a 12-minute work interval.';
    }
    if (wearsCorrection) {
      return 'Spectacle and contact-lens wearers use a 15-minute work interval.';
    }
    return 'The standard 20-20-20 interval is 20 minutes.';
  }

  UserProfile copyWith({
    Eyewear? eyewear,
    CorrectionStatus? correction,
    bool? onboardingComplete,
    bool? practiceMode,
    int? shortBreakSeconds,
    bool? launchAtLogin,
    bool? blinkReminders,
    bool? postureReminders,
    bool? smartPause,
  }) {
    return UserProfile(
      eyewear: eyewear ?? this.eyewear,
      correction: correction ?? this.correction,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      practiceMode: practiceMode ?? this.practiceMode,
      shortBreakSeconds: shortBreakSeconds ?? this.shortBreakSeconds,
      launchAtLogin: launchAtLogin ?? this.launchAtLogin,
      blinkReminders: blinkReminders ?? this.blinkReminders,
      postureReminders: postureReminders ?? this.postureReminders,
      smartPause: smartPause ?? this.smartPause,
    );
  }

  Map<String, Object> toJson() => {
        'eyewear': eyewear.name,
        'correction': correction.name,
        'onboardingComplete': onboardingComplete,
        'practiceMode': practiceMode,
        'shortBreakSeconds': shortBreakSeconds,
        'launchAtLogin': launchAtLogin,
        'blinkReminders': blinkReminders,
        'postureReminders': postureReminders,
        'smartPause': smartPause,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      eyewear: Eyewear.values.firstWhere(
        (value) => value.name == json['eyewear'],
        orElse: () => Eyewear.none,
      ),
      correction: CorrectionStatus.values.firstWhere(
        (value) => value.name == json['correction'],
        orElse: () => CorrectionStatus.fullyCorrected,
      ),
      onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      practiceMode: json['practiceMode'] as bool? ?? false,
      shortBreakSeconds: json['shortBreakSeconds'] as int? ?? 20,
      launchAtLogin: json['launchAtLogin'] as bool? ?? false,
      blinkReminders: json['blinkReminders'] as bool? ?? true,
      postureReminders: json['postureReminders'] as bool? ?? true,
      smartPause: json['smartPause'] as bool? ?? true,
    );
  }

  static const empty = UserProfile(
    eyewear: Eyewear.none,
    correction: CorrectionStatus.fullyCorrected,
  );
}

extension EyewearLabel on Eyewear {
  String get label => switch (this) {
        Eyewear.none => 'No glasses',
        Eyewear.myopiaGlasses => 'Ordinary myopia glasses',
        Eyewear.progressive => 'Progressive or bifocal lenses',
        Eyewear.contacts => 'Contact lenses',
        Eyewear.protective => 'Protective glasses',
      };
}

extension CorrectionLabel on CorrectionStatus {
  String get label => switch (this) {
        CorrectionStatus.fullyCorrected => 'Fully corrected',
        CorrectionStatus.partiallyCorrected => 'Partially corrected',
        CorrectionStatus.notCorrected => 'Not corrected',
        CorrectionStatus.uncertain => 'Uncertain',
      };
}
