import '../../domain/entities/task.dart';

abstract class TaskRepository {
  Future<Task> createTask(Task task);
  Future<Task> updateTask(Task task);
  Future<void> deleteTask(int id);
  Future<Task?> getTaskById(int id);
  Future<List<Task>> getAllTasks();
  Future<List<Task>> getActiveTasks();
  Future<List<Task>> getCompletedTasks();
  Future<List<Task>> getTasksByCategory(String category);
  Future<List<Task>> getTasksByPriority(Priority priority);
  Stream<List<Task>> watchAllTasks();
}
