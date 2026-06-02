import 'package:isar/isar.dart';
import '../../domain/entities/task.dart';

part 'task_model.g.dart';

@collection
class TaskModel {
  Id id = Isar.autoIncrement;

  late String title;

  String? description;

  @enumerated
  late Priority priority;

  late String category;

  DateTime? deadline;

  late bool isCompleted;

  late DateTime createdAt;

  @Index()
  late bool isCompletedIndex;

  @Index()
  late String categoryIndex;

  /// Converts model to domain entity
  Task toEntity() {
    return Task(
      id: id,
      title: title,
      description: description,
      priority: priority,
      category: category,
      deadline: deadline,
      isCompleted: isCompleted,
      createdAt: createdAt,
    );
  }

  /// Creates model from domain entity
  static TaskModel fromEntity(Task task) {
    return TaskModel()
      ..id = task.id ?? Isar.autoIncrement
      ..title = task.title
      ..description = task.description
      ..priority = task.priority
      ..category = task.category
      ..deadline = task.deadline
      ..isCompleted = task.isCompleted
      ..createdAt = task.createdAt
      ..isCompletedIndex = task.isCompleted
      ..categoryIndex = task.category;
  }
}
