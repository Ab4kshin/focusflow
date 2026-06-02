import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/stats_provider.dart';

/// A single bar in the chart with its label and value.
class _ChartBar {
  final String label;
  final double minutes;

  _ChartBar({required this.label, required this.minutes});
}

class StatsChart extends ConsumerWidget {
  const StatsChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(selectedRangeStatsProvider);
    final range = ref.watch(selectedDateRangeProvider);

    return statsAsync.when(
      data: (stats) {
        if (stats.isEmpty) {
          return _buildEmptyCard(context);
        }

        // Aggregate the raw daily stats into a smaller set of bars so that
        // month / 3-month views stay readable instead of cramming 30-90 bars.
        final bars = _buildBars(stats, range);

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _getMaxY(bars),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final minutes = rod.toY.round();
                        final hours = minutes ~/ 60;
                        final mins = minutes % 60;
                        final label = hours > 0 ? '${hours}h ${mins}m' : '${mins}m';
                        return BarTooltipItem(
                          label,
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= bars.length) {
                            return const SizedBox.shrink();
                          }
                          // When there are many bars, only label every other one
                          // so the date text doesn't overlap.
                          final labelStep = bars.length > 8 ? 2 : 1;
                          if (index % labelStep != 0) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              bars[index].label,
                              style: const TextStyle(fontSize: 9),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: 30,
                        getTitlesWidget: (value, meta) {
                          if (value == 0) return const Text('0');
                          final hours = value ~/ 60;
                          if (hours > 0) {
                            return Text('${hours}h');
                          }
                          return Text('${value.toInt()}m');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 30,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Theme.of(context).brightness == Brightness.light
                            ? AppColors.dividerLight
                            : AppColors.dividerDark,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: _buildBarGroups(bars),
                ),
              ),
            ),
          ),
        );
      },
      loading: () => const Card(
        child: SizedBox(
          height: 250,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, _) => Card(
        child: SizedBox(
          height: 250,
          child: Center(child: Text('Error: $error')),
        ),
      ),
    );
  }

  Widget _buildEmptyCard(BuildContext context) {
    return Card(
      child: SizedBox(
        height: 250,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.bar_chart,
                size: 48,
                color: AppColors.textTertiaryLight,
              ),
              const SizedBox(height: 12),
              Text(
                'No data yet',
                style: AppTextStyles.bodyMedium(context),
              ),
              const SizedBox(height: 4),
              Text(
                'Complete focus sessions to see your progress',
                style: AppTextStyles.bodySmall(context),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Aggregates daily stats into a readable number of bars depending on range.
  /// - Week: one bar per day (7 bars)
  /// - Month / 3 months: one bar per week, summing the daily focus minutes
  List<_ChartBar> _buildBars(List stats, DateRange range) {
    if (range == DateRange.week) {
      const dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return stats.map<_ChartBar>((s) {
        final date = s.date as DateTime;
        return _ChartBar(
          label: dayNames[date.weekday - 1],
          minutes: (s.totalFocusMinutes as int).toDouble(),
        );
      }).toList();
    }

    // Group by week for month and 3-month ranges.
    final bars = <_ChartBar>[];
    for (int i = 0; i < stats.length; i += 7) {
      final end = (i + 7 <= stats.length) ? i + 7 : stats.length;
      final chunk = stats.sublist(i, end);

      double total = 0;
      for (final s in chunk) {
        total += (s.totalFocusMinutes as int).toDouble();
      }

      final firstDate = chunk.first.date as DateTime;
      bars.add(_ChartBar(
        label: '${firstDate.day}/${firstDate.month}',
        minutes: total,
      ));
    }
    return bars;
  }

  List<BarChartGroupData> _buildBarGroups(List<_ChartBar> bars) {
    return List.generate(bars.length, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: bars[index].minutes,
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
            ),
            gradient: LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.primary.withValues(alpha: 0.7),
              ],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
          ),
        ],
      );
    });
  }

  double _getMaxY(List<_ChartBar> bars) {
    if (bars.isEmpty) return 120;

    final maxMinutes = bars
        .map((b) => b.minutes)
        .reduce((a, b) => a > b ? a : b);

    // Round up to nearest 30 minutes.
    final roundedMax = ((maxMinutes / 30).ceil() * 30).toDouble();

    // Ensure minimum height.
    return roundedMax < 60 ? 60 : roundedMax;
  }
}
