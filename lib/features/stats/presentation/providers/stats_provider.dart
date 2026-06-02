import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../main.dart';
import '../../../tasks/presentation/providers/tasks_provider.dart';
import '../../../timer/presentation/providers/timer_provider.dart';
import '../../domain/entities/stats.dart';
import '../../domain/repositories/stats_repository.dart';
import '../../data/repositories/stats_repository_impl.dart';

// Repository provider
final statsRepositoryProvider = Provider<StatsRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return StatsRepositoryImpl(isar);
});

// Today's stats provider
// Watches tasks and sessions streams so it recalculates when they change
final todayStatsProvider = FutureProvider<DailyStats>((ref) async {
  // Watch tasks to trigger recalculation when tasks change
  ref.watch(tasksStreamProvider);
  ref.watch(sessionHistoryProvider);

  final repository = ref.watch(statsRepositoryProvider);
  return repository.getDailyStats(DateTime.now());
});

// Current week stats provider
final weekStatsProvider = FutureProvider<WeeklyStats>((ref) async {
  ref.watch(tasksStreamProvider);
  ref.watch(sessionHistoryProvider);

  final repository = ref.watch(statsRepositoryProvider);
  final now = DateTime.now();
  final weekStart = now.subtract(Duration(days: now.weekday - 1));
  final weekStartDate = DateTime(weekStart.year, weekStart.month, weekStart.day);
  return repository.getWeeklyStats(weekStartDate);
});

// Last 30 days stats provider
final monthStatsProvider = FutureProvider<List<DailyStats>>((ref) async {
  ref.watch(tasksStreamProvider);
  ref.watch(sessionHistoryProvider);

  final repository = ref.watch(statsRepositoryProvider);
  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day);
  final start = end.subtract(const Duration(days: 29));
  return repository.getStatsForDateRange(start, end);
});

// Streak provider
final streakProvider = FutureProvider<Streak>((ref) async {
  ref.watch(sessionHistoryProvider);

  final repository = ref.watch(statsRepositoryProvider);
  return repository.getStreak();
});

// Selected date range state
enum DateRange { week, month, threeMonths }

final selectedDateRangeProvider = StateProvider<DateRange>((ref) => DateRange.week);

// Stats for selected date range
final selectedRangeStatsProvider = FutureProvider<List<DailyStats>>((ref) async {
  ref.watch(sessionHistoryProvider);

  final repository = ref.watch(statsRepositoryProvider);
  final range = ref.watch(selectedDateRangeProvider);
  final now = DateTime.now();
  final end = DateTime(now.year, now.month, now.day);

  DateTime start;
  switch (range) {
    case DateRange.week:
      start = end.subtract(const Duration(days: 6));
      break;
    case DateRange.month:
      start = end.subtract(const Duration(days: 29));
      break;
    case DateRange.threeMonths:
      start = end.subtract(const Duration(days: 89));
      break;
  }

  return repository.getStatsForDateRange(start, end);
});
