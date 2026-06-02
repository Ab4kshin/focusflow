import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../main.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../../data/repositories/task_repository_impl.dart';

// Repository provider
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return TaskRepositoryImpl(isar);
});

// Tasks stream provider
final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.watchAllTasks();
});

// Active tasks provider
final activeTasksProvider = FutureProvider<List<Task>>((ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getActiveTasks();
});

// Completed tasks provider
final completedTasksProvider = FutureProvider<List<Task>>((ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getCompletedTasks();
});

// Task filter state
enum TaskFilter { all, active, completed }

final taskFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.active);

// Filtered tasks provider
final filteredTasksProvider = StreamProvider<List<Task>>((ref) {
  final filter = ref.watch(taskFilterProvider);
  final tasksAsync = ref.watch(tasksStreamProvider);

  return tasksAsync.when(
    data: (tasks) {
      switch (filter) {
        case TaskFilter.all:
          return Stream.value(tasks);
        case TaskFilter.active:
          return Stream.value(tasks.where((t) => !t.isCompleted).toList());
        case TaskFilter.completed:
          return Stream.value(tasks.where((t) => t.isCompleted).toList());
      }
    },
    loading: () => const Stream.empty(),
    error: (_, _) => const Stream.empty(),
  );
});

// Task notifier for CRUD operations
final taskNotifierProvider = StateNotifierProvider<TaskNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return TaskNotifier(repository);
});

class TaskNotifier extends StateNotifier<AsyncValue<void>> {
  final TaskRepository _repository;

  TaskNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<void> createTask({
    required String title,
    String? description,
    required Priority priority,
    required String category,
    DateTime? deadline,
  }) async {
    state = const AsyncValue.loading();
    try {
      final task = Task(
        title: title,
        description: description,
        priority: priority,
        category: category,
        deadline: deadline,
        isCompleted: false,
        createdAt: DateTime.now(),
      );
      await _repository.createTask(task);
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateTask(Task task) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateTask(task);
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    state = const AsyncValue.loading();
    try {
      final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
      await _repository.updateTask(updatedTask);
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteTask(int id) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteTask(id);
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateTaskPriority(Task task, Priority priority) async {
    final updatedTask = task.copyWith(priority: priority);
    await updateTask(updatedTask);
  }

  Future<void> updateTaskCategory(Task task, String category) async {
    final updatedTask = task.copyWith(category: category);
    await updateTask(updatedTask);
  }

  Future<void> updateTaskDeadline(Task task, DateTime? deadline) async {
    final updatedTask = task.copyWith(deadline: deadline);
    await updateTask(updatedTask);
  }
}

// Task statistics provider
final taskStatsProvider = StreamProvider<TaskStats>((ref) {
  final tasksAsync = ref.watch(tasksStreamProvider);

  return tasksAsync.when(
    data: (tasks) {
      final total = tasks.length;
      final completed = tasks.where((t) => t.isCompleted).length;
      final active = tasks.where((t) => !t.isCompleted).length;
      final overdue = tasks.where((t) => t.isOverdue && !t.isCompleted).length;
      final dueToday = tasks.where((t) => t.isDeadlineToday && !t.isCompleted).length;

      return Stream.value(TaskStats(
        total: total,
        completed: completed,
        active: active,
        overdue: overdue,
        dueToday: dueToday,
      ));
    },
    loading: () => Stream.value(TaskStats.empty()),
    error: (_, _) => Stream.value(TaskStats.empty()),
  );
});

class TaskStats {
  final int total;
  final int completed;
  final int active;
  final int overdue;
  final int dueToday;

  TaskStats({
    required this.total,
    required this.completed,
    required this.active,
    required this.overdue,
    required this.dueToday,
  });

  factory TaskStats.empty() {
    return TaskStats(
      total: 0,
      completed: 0,
      active: 0,
      overdue: 0,
      dueToday: 0,
    );
  }

  double get completionRate {
    if (total == 0) return 0.0;
    return completed / total;
  }
}
