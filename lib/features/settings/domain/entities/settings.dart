class Settings {
  final int focusDuration; // minutes
  final int shortBreakDuration; // minutes
  final int longBreakDuration; // minutes
  final bool autoStartBreaks;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final int dailyGoalMinutes;
  final bool isDarkMode;

  Settings({
    required this.focusDuration,
    required this.shortBreakDuration,
    required this.longBreakDuration,
    required this.autoStartBreaks,
    required this.soundEnabled,
    required this.vibrationEnabled,
    required this.dailyGoalMinutes,
    required this.isDarkMode,
  });

  /// Creates default settings
  factory Settings.defaultSettings() {
    return Settings(
      focusDuration: 25,
      shortBreakDuration: 5,
      longBreakDuration: 15,
      autoStartBreaks: false,
      soundEnabled: true,
      vibrationEnabled: true,
      dailyGoalMinutes: 120,
      isDarkMode: false,
    );
  }

  /// Creates a copy with updated fields
  Settings copyWith({
    int? focusDuration,
    int? shortBreakDuration,
    int? longBreakDuration,
    bool? autoStartBreaks,
    bool? soundEnabled,
    bool? vibrationEnabled,
    int? dailyGoalMinutes,
    bool? isDarkMode,
  }) {
    return Settings(
      focusDuration: focusDuration ?? this.focusDuration,
      shortBreakDuration: shortBreakDuration ?? this.shortBreakDuration,
      longBreakDuration: longBreakDuration ?? this.longBreakDuration,
      autoStartBreaks: autoStartBreaks ?? this.autoStartBreaks,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Settings &&
        other.focusDuration == focusDuration &&
        other.shortBreakDuration == shortBreakDuration &&
        other.longBreakDuration == longBreakDuration &&
        other.autoStartBreaks == autoStartBreaks &&
        other.soundEnabled == soundEnabled &&
        other.vibrationEnabled == vibrationEnabled &&
        other.dailyGoalMinutes == dailyGoalMinutes &&
        other.isDarkMode == isDarkMode;
  }

  @override
  int get hashCode {
    return Object.hash(
      focusDuration,
      shortBreakDuration,
      longBreakDuration,
      autoStartBreaks,
      soundEnabled,
      vibrationEnabled,
      dailyGoalMinutes,
      isDarkMode,
    );
  }

  @override
  String toString() {
    return 'Settings(focus: $focusDuration min, shortBreak: $shortBreakDuration min, '
        'longBreak: $longBreakDuration min, dailyGoal: $dailyGoalMinutes min, '
        'darkMode: $isDarkMode)';
  }
}
