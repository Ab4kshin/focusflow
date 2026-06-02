import 'package:isar/isar.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final Isar isar;

  TaskRepositoryImpl(this.isar);

  @override
  Future<Task> createTask(Task task) async {
    final model = TaskModel.fromEntity(task);
    await isar.writeTxn(() async {
      await isar.taskModels.put(model);
    });
    return model.toEntity();
  }

  @override
  Future<Task> updateTask(Task task) async {
    if (task.id == null) {
      throw ArgumentError('Task ID cannot be null for update');
    }
    final model = TaskModel.fromEntity(task);
    await isar.writeTxn(() async {
      await isar.taskModels.put(model);
    });
    return model.toEntity();
  }

  @override
  Future<void> deleteTask(int id) async {
    await isar.writeTxn(() async {
      await isar.taskModels.delete(id);
    });
  }

  @override
  Future<Task?> getTaskById(int id) async {
    final model = await isar.taskModels.get(id);
    return model?.toEntity();
  }

  @override
  Future<List<Task>> getAllTasks() async {
    final models = await isar.taskModels
        .where()
        .sortByCreatedAtDesc()
        .findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Task>> getActiveTasks() async {
    final models = await isar.taskModels
        .filter()
        .isCompletedEqualTo(false)
        .sortByCreatedAtDesc()
        .findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Task>> getCompletedTasks() async {
    final models = await isar.taskModels
        .filter()
        .isCompletedEqualTo(true)
        .sortByCreatedAtDesc()
        .findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Task>> getTasksByCategory(String category) async {
    final models = await isar.taskModels
        .filter()
        .categoryEqualTo(category)
        .sortByCreatedAtDesc()
        .findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<Task>> getTasksByPriority(Priority priority) async {
    final models = await isar.taskModels
        .filter()
        .priorityEqualTo(priority)
        .sortByCreatedAtDesc()
        .findAll();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Stream<List<Task>> watchAllTasks() {
    return isar.taskModels
        .where()
        .sortByCreatedAtDesc()
        .watch(fireImmediately: true)
        .map((models) => models.map((m) => m.toEntity()).toList());
  }
}
