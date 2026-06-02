import 'package:isar/isar.dart';
import '../../../timer/data/models/session_model.dart';
import '../../../tasks/data/models/task_model.dart';
import '../../domain/entities/stats.dart';
import '../../domain/repositories/stats_repository.dart';
import '../../../timer/domain/entities/session.dart';

class StatsRepositoryImpl implements StatsRepository {
  final Isar isar;

  StatsRepositoryImpl(this.isar);

  @override
  Future<DailyStats> getDailyStats(DateTime date) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    // Get completed sessions for the day
    final sessions = await isar.sessionModels
        .filter()
        .isCompletedEqualTo(true)
        .startTimeBetween(startOfDay, endOfDay)
        .findAll();

    // Calculate total focus time (only focus sessions)
    int totalFocusMinutes = 0;
    for (final session in sessions) {
      if (session.type == SessionType.focus) {
        totalFocusMinutes += session.durationMinutes;
      }
    }

    // Get completed tasks for the day (all completed tasks, not just created today)
    // Since we don't have completedAt field, we count all completed tasks
    final allTasks = await isar.taskModels.where().findAll();
    final completedTasksCount = allTasks.where((t) => t.isCompleted).length;

    return DailyStats(
      date: date,
      totalFocusMinutes: totalFocusMinutes,
      sessionsCompleted: sessions.length,
      tasksCompleted: completedTasksCount,
    );
  }

  @override
  Future<WeeklyStats> getWeeklyStats(DateTime weekStart) async {
    final weekEnd = weekStart.add(const Duration(days: 7));

    // Get all sessions for the week
    final sessions = await isar.sessionModels
        .filter()
        .isCompletedEqualTo(true)
        .startTimeBetween(weekStart, weekEnd)
        .findAll();

    // Calculate total focus time
    int totalFocusMinutes = 0;
    int focusSessionCount = 0;
    for (final session in sessions) {
      if (session.type == SessionType.focus) {
        totalFocusMinutes += session.durationMinutes;
        focusSessionCount++;
      }
    }

    // Calculate average session length
    double averageSessionLength = focusSessionCount > 0
        ? totalFocusMinutes / focusSessionCount
        : 0;

    // Get completed tasks (all completed tasks)
    final allTasks = await isar.taskModels.where().findAll();
    final completedTasksCount = allTasks.where((t) => t.isCompleted).length;

    // Get daily stats for each day
    final dailyStats = <DailyStats>[];
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final stats = await getDailyStats(day);
      dailyStats.add(stats);
    }

    return WeeklyStats(
      weekStart: weekStart,
      totalFocusMinutes: totalFocusMinutes,
      sessionsCompleted: sessions.length,
      tasksCompleted: completedTasksCount,
      averageSessionLength: averageSessionLength,
      dailyStats: dailyStats,
    );
  }

  @override
  Future<List<DailyStats>> getStatsForDateRange(
      DateTime start, DateTime end) async {
    final stats = <DailyStats>[];
    DateTime current = start;

    while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
      final dayStats = await getDailyStats(current);
      stats.add(dayStats);
      current = current.add(const Duration(days: 1));
    }

    return stats;
  }

  @override
  Future<Streak> getStreak() async {
    // Get all completed focus sessions, sorted by date
    final sessions = await isar.sessionModels
        .filter()
        .isCompletedEqualTo(true)
        .typeEqualTo(SessionType.focus)
        .sortByStartTimeDesc()
        .findAll();

    if (sessions.isEmpty) {
      return Streak.empty();
    }

    // Get unique dates with sessions
    final datesWithSessions = <DateTime>{};
    for (final session in sessions) {
      final date = DateTime(
        session.startTime.year,
        session.startTime.month,
        session.startTime.day,
      );
      datesWithSessions.add(date);
    }

    final sortedDates = datesWithSessions.toList()..sort((a, b) => b.compareTo(a));

    // Calculate current streak
    int currentStreak = 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    DateTime checkDate = today;
    if (!sortedDates.contains(today)) {
      checkDate = yesterday;
    }

    for (final date in sortedDates) {
      if (date == checkDate) {
        currentStreak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else if (date.isBefore(checkDate)) {
        break;
      }
    }

    // Calculate longest streak
    int longestStreak = 0;
    int tempStreak = 1;

    for (int i = 0; i < sortedDates.length - 1; i++) {
      final diff = sortedDates[i].difference(sortedDates[i + 1]).inDays;
      if (diff == 1) {
        tempStreak++;
        if (tempStreak > longestStreak) {
          longestStreak = tempStreak;
        }
      } else {
        tempStreak = 1;
      }
    }

    if (longestStreak == 0) longestStreak = 1;
    if (currentStreak > longestStreak) longestStreak = currentStreak;

    return Streak(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      lastSessionDate: sessions.first.startTime,
    );
  }
}
