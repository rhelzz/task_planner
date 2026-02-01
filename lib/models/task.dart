enum TaskPriority {
  high('High', 'Tinggi'),
  medium('Medium', 'Menengah'),
  low('Low', 'Rendah');

  final String value;
  final String displayName;
  
  const TaskPriority(this.value, this.displayName);

  static TaskPriority fromString(String value) {
    return TaskPriority.values.firstWhere(
      (e) => e.value == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

class Task {
  final int? id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime dueDate;
  final TaskPriority priority;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.dueDate,
    this.priority = TaskPriority.medium,
  });

  // Convert Task object to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'dueDate': dueDate.toIso8601String(),
      'priority': priority.value,
    };
  }

  // Create Task object from Map
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      isCompleted: map['isCompleted'] == 1,
      priority: TaskPriority.fromString(map['priority'] as String? ?? 'Medium'),
      dueDate: DateTime.parse(map['dueDate'] as String),
    );
  }

  // Create a copy of Task with updated fields
  Task copyWith({
    int? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? dueDate,
    TaskPriority? priority,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
    );
  }
}
