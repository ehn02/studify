part of '../main.dart';

class PlannerTask {
  String id;
  String title;
  String description;
  String category;
  String priority;
  String label;
  DateTime dueDate;
  bool completed;
  bool pinned;

  PlannerTask({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.label,
    required this.dueDate,
    this.completed = false,
    this.pinned = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'label': label,
        'dueDate': dueDate.toIso8601String(),
        'completed': completed,
        'pinned': pinned,
      };

  factory PlannerTask.fromJson(Map<String, dynamic> json) {
    return PlannerTask(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'School',
      priority: json['priority']?.toString() ?? 'Important but Not Urgent',
      label: json['label']?.toString() ?? 'General',
      dueDate: DateTime.tryParse(json['dueDate']?.toString() ?? '') ??
          DateTime.now(),
      completed: json['completed'] == true,
      pinned: json['pinned'] == true,
    );
  }
}
