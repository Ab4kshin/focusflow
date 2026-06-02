import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/time_formatter.dart';
import '../providers/stats_provider.dart';
import '../widgets/streak_counter.dart';
import '../widgets/stats_chart.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayStatsAsync = ref.watch(todayStatsProvider);
    final weekStatsAsync = ref.watch(weekStatsProvider);
    final streakAsync = ref.watch(streakProvider);
    final selectedRange = ref.watch(selectedDateRangeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(todayStatsProvider);
            ref.invalidate(weekStatsProvider);
            ref.invalidate(streakProvider);
            ref.invalidate(selectedRangeStatsProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Streak Counter
                streakAsync.when(
                  data: (streak) => StreakCounter(streak: streak),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, _) => const SizedBox.shrink(),
                ),

                const SizedBox(height: 24),

                // Today's Stats
                Text(
                  'Today',
                  style: AppTextStyles.titleLarge(context),
                ),
                const SizedBox(height: 12),

                todayStatsAsync.when(
                  data: (stats) => _buildTodayStats(context, stats),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, _) => const Text('Error loading today\'s stats'),
                ),

                const SizedBox(height: 24),

                // This Week Summary
                Text(
                  'This Week',
                  style: AppTextStyles.titleLarge(context),
                ),
                const SizedBox(height: 12),

                weekStatsAsync.when(
                  data: (stats) => _buildWeekStats(context, stats),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (_, _) => const Text('Error loading week stats'),
                ),

                const SizedBox(height: 24),

                // Chart Section
                Text(
                  'Focus Time',
                  style: AppTextStyles.titleLarge(context),
                ),
                const SizedBox(height: 8),
                _buildRangeSelector(context, ref, selectedRange),
                const SizedBox(height: 12),

                StatsChart(),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodayStats(BuildContext context, stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatColumn(
              context,
              TimeFormatter.formatDuration(stats.totalFocusMinutes),
              'Focus Time',
              Icons.timer,
              AppColors.primary,
            ),
            _buildStatColumn(
              context,
              '${stats.sessionsCompleted}',
              'Sessions',
              Icons.check_circle,
              AppColors.success,
            ),
            _buildStatColumn(
              context,
              '${stats.tasksCompleted}',
              'Tasks',
              Icons.task_alt,
              AppColors.secondary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekStats(BuildContext context, stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn(
                  context,
                  TimeFormatter.formatDuration(stats.totalFocusMinutes),
                  'Total Focus',
                  Icons.timer,
                  AppColors.primary,
                ),
                _buildStatColumn(
                  context,
                  '${stats.sessionsCompleted}',
                  'Sessions',
                  Icons.check_circle,
                  AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatColumn(
                  context,
                  TimeFormatter.formatDuration(
                      stats.averageSessionLength.round()),
                  'Avg Session',
                  Icons.trending_up,
                  AppColors.warning,
                ),
                _buildStatColumn(
                  context,
                  '${stats.tasksCompleted}',
                  'Tasks Done',
                  Icons.task_alt,
                  AppColors.secondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(
    BuildContext context,
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.titleLarge(context).copyWith(color: color),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodySmall(context),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildRangeSelector(
    BuildContext context,
    WidgetRef ref,
    DateRange selectedRange,
  ) {
    return SegmentedButton<DateRange>(
      showSelectedIcon: false,
      style: ButtonStyle(
        textStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      segments: const [
        ButtonSegment(
          value: DateRange.week,
          label: Text('Week'),
        ),
        ButtonSegment(
          value: DateRange.month,
          label: Text('Month'),
        ),
        ButtonSegment(
          value: DateRange.threeMonths,
          label: Text('3 Months'),
        ),
      ],
      selected: {selectedRange},
      onSelectionChanged: (Set<DateRange> newSelection) {
        ref.read(selectedDateRangeProvider.notifier).state = newSelection.first;
      },
    );
  }
}
