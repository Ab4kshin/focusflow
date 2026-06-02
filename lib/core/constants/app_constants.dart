class AppConstants {
  // Default Timer Durations (in minutes)
  static const int defaultFocusDuration = 25;
  static const int defaultShortBreakDuration = 5;
  static const int defaultLongBreakDuration = 15;
  static const int defaultDailyGoalMinutes = 120; // 2 hours

  // Timer Settings
  static const int minDuration = 1;
  static const int maxDuration = 180; // 3 hours
  static const int durationStep = 5;

  // Session Settings
  static const int sessionsBeforeLongBreak = 4;

  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double largePadding = 24.0;
  static const double smallPadding = 8.0;
  static const double defaultBorderRadius = 12.0;
  static const double largeBorderRadius = 16.0;
  static const double cardElevation = 0.0;

  // Task Categories
  static const List<String> defaultCategories = [
    'Work',
    'Personal',
    'Study',
    'Health',
    'Other',
  ];

  // Stats
  static const int daysInWeek = 7;
  static const int daysInMonth = 30;
  static const int maxStreakToShow = 999;

  // Database
  static const String databaseName = 'focusflow_db';
}
