import 'package:flutter_test/flutter_test.dart';
import 'package:studify/main.dart';

void main() {
  test('task data survives local serialization', () {
    final task = PlannerTask(
      id: 'one',
      title: 'Read chapter 3',
      description: 'Take notes',
      category: 'School',
      priority: 'Important but Not Urgent',
      label: 'Assignment',
      dueDate: DateTime(2026, 12, 5),
      completed: true,
      pinned: true,
    );
    final restored = PlannerTask.fromJson(task.toJson());
    expect(restored.title, task.title);
    expect(restored.completed, isTrue);
    expect(restored.pinned, isTrue);
    expect(restored.dueDate, task.dueDate);
  });
}
