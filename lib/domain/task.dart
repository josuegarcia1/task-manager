enum TaskStatus { pending, inProgress, completed }
enum TaskPriority { low, medium, high }
enum TaskCategory { work, personal, study }

extension StatusLabel on TaskStatus {
  String get label => switch (this) {
    TaskStatus.pending => 'Pendiente',
    TaskStatus.inProgress => 'En progreso',
    TaskStatus.completed => 'Completada',
  };
}
extension PriorityLabel on TaskPriority {
  String get label => switch (this) {
    TaskPriority.low => 'Baja',
    TaskPriority.medium => 'Media',
    TaskPriority.high => 'Alta',
  };
}
extension CategoryLabel on TaskCategory {
  String get label => switch (this) {
    TaskCategory.work => 'Trabajo',
    TaskCategory.personal => 'Personal',
    TaskCategory.study => 'Estudios',
  };
}

class Task {
  const Task({required this.id, required this.title, required this.createdAt,
    this.description = '', this.status = TaskStatus.pending,
    this.priority = TaskPriority.medium, this.category = TaskCategory.personal,
    this.dueDate});
  final String id, title, description;
  final DateTime createdAt;
  final TaskStatus status;
  final TaskPriority priority;
  final TaskCategory category;
  final DateTime? dueDate;

  bool isOverdue(DateTime now) {
    if (dueDate == null || status == TaskStatus.completed) return false;
    final today = DateTime(now.year, now.month, now.day);
    return DateTime(dueDate!.year, dueDate!.month, dueDate!.day).isBefore(today);
  }
  Task withStatus(TaskStatus next) => Task(id: id, title: title,
    description: description, createdAt: createdAt, status: next,
    priority: priority, category: category, dueDate: dueDate);
  Map<String, dynamic> toJson() => {'id': id, 'title': title,
    'description': description, 'createdAt': createdAt.toIso8601String(),
    'status': status.name, 'priority': priority.name, 'category': category.name,
    'dueDate': dueDate?.toIso8601String()};
  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as String, title: json['title'] as String,
    description: json['description'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    status: TaskStatus.values.byName(json['status'] as String),
    priority: TaskPriority.values.byName(json['priority'] as String),
    category: TaskCategory.values.byName(json['category'] as String),
    dueDate: json['dueDate'] == null ? null : DateTime.parse(json['dueDate'] as String));
}

List<Task> selectTasks(Iterable<Task> tasks, {String query = '', TaskStatus? status,
    TaskCategory? category, TaskPriority? priority}) {
  final q = query.trim().toLowerCase();
  final result = tasks.where((t) => (status == null || t.status == status) &&
    (category == null || t.category == category) && (priority == null || t.priority == priority) &&
    (q.isEmpty || '${t.title} ${t.description}'.toLowerCase().contains(q))).toList();
  result.sort((a,b) {
    final completed = (a.status == TaskStatus.completed ? 1 : 0)
      .compareTo(b.status == TaskStatus.completed ? 1 : 0);
    if (completed != 0) return completed;
    final priorityOrder = b.priority.index.compareTo(a.priority.index);
    if (priorityOrder != 0) return priorityOrder;
    if (a.dueDate != null && b.dueDate != null) {
      final dueOrder = a.dueDate!.compareTo(b.dueDate!);
      if (dueOrder != 0) return dueOrder;
    } else if (a.dueDate != null) { return -1; }
    else if (b.dueDate != null) { return 1; }
    return b.createdAt.compareTo(a.createdAt);
  });
  return result;
}
