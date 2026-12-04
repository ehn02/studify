import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  test('local accounts hash passwords and keep separate data keys', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await LocalAccount.create(
        prefs, 'First@Example.com', 'First', 'Secret123!abc');
    await LocalAccount.create(
        prefs, 'second@example.com', 'Second', 'Secret123!abc');

    final first = LocalAccount.read(prefs, 'first@example.com')!;
    final second = LocalAccount.read(prefs, 'second@example.com')!;
    expect(first['passwordHash'], isNot('Secret123!abc'));
    expect(first['passwordHash'], isNot(second['passwordHash']));
    expect(
        await LocalAccount.matches('Secret123!abc', first['salt'] as String,
            first['passwordHash'] as String),
        isTrue);
    expect(
        await LocalAccount.matches(
            'wrong', first['salt'] as String, first['passwordHash'] as String),
        isFalse);
    expect(LocalAccount.dataKey('first@example.com', 'tasks'),
        isNot(LocalAccount.dataKey('second@example.com', 'tasks')));
  });
  test('existing password hashes remain valid', () async {
    expect(
      await LocalAccount.matches(
        'Secret123!abc',
        'Zml4ZWQtc2FsdC1mb3ItdGVzdA==',
        'CJd8KefAaOUDN6u9YVDUofpcfrjJ3G+tghwtd74yxg8=',
      ),
      isTrue,
    );
  });

}
