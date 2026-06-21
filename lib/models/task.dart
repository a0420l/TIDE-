import 'package:cloud_firestore/cloud_firestore.dart';

enum Priority { low, medium, high }

class Task {
  final String id;
  final String title;
  final bool isDone;
  final Priority priority;
  final DateTime? createdAt;

  const Task({
    required this.id,
    required this.title,
    this.isDone = false,
    this.priority = Priority.medium,
    this.createdAt,
  });

  /// Build a Task from a Firestore document.
  factory Task.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Task(
      id: doc.id,
      title: (data['title'] as String?) ?? '',
      isDone: (data['done'] as bool?) ?? false,
      priority: _priorityFromName(data['priority'] as String?),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert a Task into a map for Firestore writes.
  /// Single source of truth for field names — used by TaskRepository.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'done': isDone,
      'priority': priority.name,
      'createdAt': createdAt == null
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt!),
    };
  }

  Task copyWith({
    String? id,
    String? title,
    bool? isDone,
    Priority? priority,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

Priority _priorityFromName(String? value) {
  switch (value) {
    case 'high':
      return Priority.high;
    case 'low':
      return Priority.low;
    default:
      return Priority.medium;
  }
}
