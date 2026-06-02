import '../../domain/entities/stats.dart';

abstract class StatsRepository {
  Future<DailyStats> getDailyStats(DateTime date);
  Future<WeeklyStats> getWeeklyStats(DateTime weekStart);
  Future<List<DailyStats>> getStatsForDateRange(DateTime start, DateTime end);
  Future<Streak> getStreak();
}
