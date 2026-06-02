enum Priority {
  low,
  medium,
  high,
}

class Task {
  final int? id;
  final String title;
  final String? description;
  final Priority priority;
  final String category;
  final DateTime? deadline;
  final bool isCompleted;
  final DateTime createdAt;

  Task({
    this.id,
    required this.title,
    this.description,
    required this.priority,
    required this.category,
    this.deadline,
    required this.isCompleted,
    required this.createdAt,
  });

  /// Creates a copy with updated fields
  Task copyWith({
    int? id,
    String? title,
    String? description,
    Priority? priority,
    String? category,
    DateTime? deadline,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      deadline: deadline ?? this.deadline,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Checks if task is overdue
  bool get isOverdue {
    if (deadline == null || isCompleted) return false;
    return DateTime.now().isAfter(deadline!);
  }

  /// Checks if deadline is today
  bool get isDeadlineToday {
    if (deadline == null) return false;
    final now = DateTime.now();
    return deadline!.year == now.year &&
        deadline!.month == now.month &&
        deadline!.day == now.day;
  }

  /// Checks if deadline is tomorrow
  bool get isDeadlineTomorrow {
    if (deadline == null) return false;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return deadline!.year == tomorrow.year &&
        deadline!.month == tomorrow.month &&
        deadline!.day == tomorrow.day;
  }

  /// Gets days until deadline
  int? get daysUntilDeadline {
    if (deadline == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final deadlineDay = DateTime(deadline!.year, deadline!.month, deadline!.day);
    return deadlineDay.difference(today).inDays;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Task &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.priority == priority &&
        other.category == category &&
        other.deadline == deadline &&
        other.isCompleted == isCompleted &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      title,
      description,
      priority,
      category,
      deadline,
      isCompleted,
      createdAt,
    );
  }

  @override
  String toString() {
    return 'Task(id: $id, title: $title, priority: $priority, '
        'category: $category, isCompleted: $isCompleted)';
  }
}
