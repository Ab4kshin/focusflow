class DailyStats {
  final DateTime date;
  final int totalFocusMinutes;
  final int sessionsCompleted;
  final int tasksCompleted;

  DailyStats({
    required this.date,
    required this.totalFocusMinutes,
    required this.sessionsCompleted,
    required this.tasksCompleted,
  });

  /// Creates empty stats for a date
  factory DailyStats.empty(DateTime date) {
    return DailyStats(
      date: date,
      totalFocusMinutes: 0,
      sessionsCompleted: 0,
      tasksCompleted: 0,
    );
  }

  /// Creates a copy with updated fields
  DailyStats copyWith({
    DateTime? date,
    int? totalFocusMinutes,
    int? sessionsCompleted,
    int? tasksCompleted,
  }) {
    return DailyStats(
      date: date ?? this.date,
      totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
      sessionsCompleted: sessionsCompleted ?? this.sessionsCompleted,
      tasksCompleted: tasksCompleted ?? this.tasksCompleted,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is DailyStats &&
        other.date == date &&
        other.totalFocusMinutes == totalFocusMinutes &&
        other.sessionsCompleted == sessionsCompleted &&
        other.tasksCompleted == tasksCompleted;
  }

  @override
  int get hashCode {
    return Object.hash(
      date,
      totalFocusMinutes,
      sessionsCompleted,
      tasksCompleted,
    );
  }

  @override
  String toString() {
    return 'DailyStats(date: $date, focus: $totalFocusMinutes min, '
        'sessions: $sessionsCompleted, tasks: $tasksCompleted)';
  }
}

class WeeklyStats {
  final DateTime weekStart;
  final int totalFocusMinutes;
  final int sessionsCompleted;
  final int tasksCompleted;
  final double averageSessionLength;
  final List<DailyStats> dailyStats;

  WeeklyStats({
    required this.weekStart,
    required this.totalFocusMinutes,
    required this.sessionsCompleted,
    required this.tasksCompleted,
    required this.averageSessionLength,
    required this.dailyStats,
  });

  /// Creates empty weekly stats
  factory WeeklyStats.empty(DateTime weekStart) {
    return WeeklyStats(
      weekStart: weekStart,
      totalFocusMinutes: 0,
      sessionsCompleted: 0,
      tasksCompleted: 0,
      averageSessionLength: 0,
      dailyStats: [],
    );
  }

  @override
  String toString() {
    return 'WeeklyStats(week: $weekStart, focus: $totalFocusMinutes min, '
        'sessions: $sessionsCompleted, avgLength: ${averageSessionLength.toStringAsFixed(1)} min)';
  }
}

class Streak {
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastSessionDate;

  Streak({
    required this.currentStreak,
    required this.longestStreak,
    this.lastSessionDate,
  });

  /// Creates empty streak
  factory Streak.empty() {
    return Streak(
      currentStreak: 0,
      longestStreak: 0,
      lastSessionDate: null,
    );
  }

  /// Creates a copy with updated fields
  Streak copyWith({
    int? currentStreak,
    int? longestStreak,
    DateTime? lastSessionDate,
  }) {
    return Streak(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastSessionDate: lastSessionDate ?? this.lastSessionDate,
    );
  }

  /// Checks if streak is active (session today or yesterday)
  bool get isActive {
    if (lastSessionDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final lastDate = DateTime(
      lastSessionDate!.year,
      lastSessionDate!.month,
      lastSessionDate!.day,
    );
    return lastDate == today || lastDate == yesterday;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Streak &&
        other.currentStreak == currentStreak &&
        other.longestStreak == longestStreak &&
        other.lastSessionDate == lastSessionDate;
  }

  @override
  int get hashCode {
    return Object.hash(currentStreak, longestStreak, lastSessionDate);
  }

  @override
  String toString() {
    return 'Streak(current: $currentStreak, longest: $longestStreak, '
        'lastSession: $lastSessionDate)';
  }
}
