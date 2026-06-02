import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/task.dart';
import '../providers/tasks_provider.dart';
import '../widgets/task_item.dart';
import '../widgets/task_form.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(filteredTasksProvider);
    final filter = ref.watch(taskFilterProvider);
    final statsAsync = ref.watch(taskStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
      ),
      body: Column(
        children: [
          // Stats bar
          statsAsync.when(
            data: (stats) => _buildStatsBar(context, stats),
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
          ),

          // Filter chips
          _buildFilterChips(context, ref, filter),

          // Tasks list
          Expanded(
            child: tasksAsync.when(
              data: (tasks) {
                if (tasks.isEmpty) {
                  return _buildEmptyState(context, filter);
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    return TaskItem(
                      task: tasks[index],
                      onTap: () => _showTaskDetails(context, ref, tasks[index]),
                      onToggle: () => ref
                          .read(taskNotifierProvider.notifier)
                          .toggleTaskCompletion(tasks[index]),
                      onDelete: () => _confirmDelete(context, ref, tasks[index]),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showTaskForm(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
    );
  }

  Widget _buildStatsBar(BuildContext context, TaskStats stats) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? AppColors.surfaceLight
            : AppColors.surfaceDark,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(context, '${stats.total}', 'Total', AppColors.primary),
          _buildStatItem(context, '${stats.active}', 'Active', AppColors.warning),
          _buildStatItem(context, '${stats.completed}', 'Done', AppColors.success),
          if (stats.overdue > 0)
            _buildStatItem(context, '${stats.overdue}', 'Overdue', AppColors.error),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.titleLarge(context).copyWith(color: color),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodySmall(context),
        ),
      ],
    );
  }

  Widget _buildFilterChips(BuildContext context, WidgetRef ref, TaskFilter filter) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildFilterChip(
            context,
            ref,
            'All',
            TaskFilter.all,
            filter == TaskFilter.all,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            context,
            ref,
            'Active',
            TaskFilter.active,
            filter == TaskFilter.active,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            context,
            ref,
            'Completed',
            TaskFilter.completed,
            filter == TaskFilter.completed,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    WidgetRef ref,
    String label,
    TaskFilter filterValue,
    bool isSelected,
  ) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        ref.read(taskFilterProvider.notifier).state = filterValue;
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, TaskFilter filter) {
    String message;
    IconData icon;

    switch (filter) {
      case TaskFilter.all:
        message = 'No tasks yet.\nCreate your first task!';
        icon = Icons.task_outlined;
        break;
      case TaskFilter.active:
        message = 'No active tasks.\nAll done! 🎉';
        icon = Icons.check_circle_outline;
        break;
      case TaskFilter.completed:
        message = 'No completed tasks yet.\nStart completing tasks!';
        icon = Icons.history;
        break;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: AppColors.textTertiaryLight),
          const SizedBox(height: 16),
          Text(
            message,
            style: AppTextStyles.bodyMedium(context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showTaskForm(BuildContext context, WidgetRef ref, {Task? task}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => TaskForm(task: task),
    );
  }

  void _showTaskDetails(BuildContext context, WidgetRef ref, Task task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => TaskForm(task: task),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task?'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(taskNotifierProvider.notifier).deleteTask(task.id!);
              Navigator.pop(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
