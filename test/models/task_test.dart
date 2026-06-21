import 'package:flutter_test/flutter_test.dart';
import 'package:tide/models/task.dart';

void main() {
  group('Task', () {
    test('defaults to medium priority and not done', () {
      const task = Task(id: '1', title: 'Write the CI workflow');

      expect(task.isDone, isFalse);
      expect(task.priority, Priority.medium);
      expect(task.createdAt, isNull);
    });

    test('copyWith overrides only the given fields', () {
      const original = Task(id: '1', title: 'Original title');

      final updated = original.copyWith(title: 'Updated title', isDone: true);

      expect(updated.id, original.id);
      expect(updated.title, 'Updated title');
      expect(updated.isDone, isTrue);
      expect(updated.priority, original.priority);
    });

    test('copyWith with no arguments returns an equivalent task', () {
      const original = Task(
        id: '42',
        title: 'Ship the Tide app',
        isDone: true,
        priority: Priority.high,
      );

      final copy = original.copyWith();

      expect(copy.id, original.id);
      expect(copy.title, original.title);
      expect(copy.isDone, original.isDone);
      expect(copy.priority, original.priority);
    });
  });
}
