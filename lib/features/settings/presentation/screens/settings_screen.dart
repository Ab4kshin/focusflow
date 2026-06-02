import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: settingsAsync.when(
        data: (settings) => SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Timer Durations Section
              Text(
                'Timer Durations',
                style: AppTextStyles.titleLarge(context),
              ),
              const SizedBox(height: 16),

              _buildDurationTile(
                context,
                ref,
                'Focus Duration',
                settings.focusDuration,
                Icons.psychology_outlined,
                AppColors.focusColor,
                (value) => ref
                    .read(settingsNotifierProvider.notifier)
                    .updateFocusDuration(value),
              ),

              _buildDurationTile(
                context,
                ref,
                'Short Break',
                settings.shortBreakDuration,
                Icons.coffee_outlined,
                AppColors.shortBreakColor,
                (value) => ref
                    .read(settingsNotifierProvider.notifier)
                    .updateShortBreakDuration(value),
              ),

              _buildDurationTile(
                context,
                ref,
                'Long Break',
                settings.longBreakDuration,
                Icons.spa_outlined,
                AppColors.longBreakColor,
                (value) => ref
                    .read(settingsNotifierProvider.notifier)
                    .updateLongBreakDuration(value),
              ),

              const SizedBox(height: 24),

              // Preferences Section
              Text(
                'Preferences',
                style: AppTextStyles.titleLarge(context),
              ),
              const SizedBox(height: 16),

              _buildSwitchTile(
                context,
                'Dark Mode',
                'Use dark theme',
                Icons.dark_mode_outlined,
                settings.isDarkMode,
                () => ref.read(settingsNotifierProvider.notifier).toggleDarkMode(),
              ),

              _buildSwitchTile(
                context,
                'Auto-start Next Session',
                'Automatically start the break after focus, and focus after a break',
                Icons.play_circle_outline,
                settings.autoStartBreaks,
                () => ref
                    .read(settingsNotifierProvider.notifier)
                    .toggleAutoStartBreaks(),
              ),

              _buildSwitchTile(
                context,
                'Sound',
                'Play sound when timer completes',
                Icons.volume_up_outlined,
                settings.soundEnabled,
                () => ref.read(settingsNotifierProvider.notifier).toggleSound(),
              ),

              _buildSwitchTile(
                context,
                'Vibration',
                'Vibrate when timer completes',
                Icons.vibration,
                settings.vibrationEnabled,
                () => ref.read(settingsNotifierProvider.notifier).toggleVibration(),
              ),

              const SizedBox(height: 24),

              // Goals Section
              Text(
                'Daily Goal',
                style: AppTextStyles.titleLarge(context),
              ),
              const SizedBox(height: 16),

              _buildDurationTile(
                context,
                ref,
                'Daily Focus Goal',
                settings.dailyGoalMinutes,
                Icons.flag_outlined,
                AppColors.warning,
                (value) => ref
                    .read(settingsNotifierProvider.notifier)
                    .updateDailyGoal(value),
              ),

              const SizedBox(height: 24),

              // About Section
              Text(
                'About',
                style: AppTextStyles.titleLarge(context),
              ),
              const SizedBox(height: 16),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Version'),
                  subtitle: const Text('1.0.0'),
                ),
              ),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text('Built with Flutter'),
                  subtitle: const Text('Clean Architecture + Riverpod'),
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildDurationTile(
    BuildContext context,
    WidgetRef ref,
    String title,
    int currentValue,
    IconData icon,
    Color color,
    Function(int) onChanged,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text('$currentValue minutes'),
        trailing: const Icon(Icons.edit_outlined),
        onTap: () => _showDurationPicker(
          context,
          title,
          currentValue,
          onChanged,
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    VoidCallback onChanged,
  ) {
    return Card(
      child: SwitchListTile(
        secondary: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        value: value,
        onChanged: (_) => onChanged(),
      ),
    );
  }

  void _showDurationPicker(
    BuildContext context,
    String title,
    int currentValue,
    Function(int) onChanged,
  ) {
    int selectedValue = currentValue;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$selectedValue minutes',
                  style: AppTextStyles.headlineMedium(context),
                ),
                const SizedBox(height: 16),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: AppColors.primary.withValues(alpha: 0.2),
                    thumbColor: AppColors.primary,
                    overlayColor: AppColors.primary.withValues(alpha: 0.15),
                    trackHeight: 6,
                    valueIndicatorColor: AppColors.primary,
                    valueIndicatorTextStyle: const TextStyle(color: Colors.white),
                  ),
                  child: Slider(
                    value: selectedValue.toDouble(),
                    min: 1,
                    max: 180,
                    divisions: 179,
                    label: '$selectedValue min',
                    onChanged: (value) {
                      setState(() {
                        selectedValue = value.round();
                      });
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('1 min', style: AppTextStyles.bodySmall(context)),
                    Text('180 min', style: AppTextStyles.bodySmall(context)),
                  ],
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              onChanged(selectedValue);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
