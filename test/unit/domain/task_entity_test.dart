import 'package:flutter_test/flutter_test.dart';

import 'package:tugaspintar/domain/entities/task.dart';

void main() {
  group('Task Entity', () {
    /// Helper untuk buat task dengan deadline relatif dari sekarang
    Task makeTask({
      String id = 'test-id',
      String title = 'Test Task',
      DateTime? deadline,
      TaskStatus status = TaskStatus.active,
    }) {
      final now = DateTime.now().toUtc();
      return Task(
        id: id,
        title: title,
        deadline: deadline ?? now.add(const Duration(days: 3)),
        status: status,
        createdAt: now,
        updatedAt: now,
      );
    }

    test('Task dengan deadline masa depan tidak overdue', () {
      final task = makeTask(
        deadline: DateTime.now().add(const Duration(days: 5)).toUtc(),
      );
      expect(task.isOverdue, false);
    });

    test('Task dengan deadline masa lalu dan status active → overdue', () {
      final task = makeTask(
        deadline: DateTime.now().subtract(const Duration(hours: 1)).toUtc(),
        status: TaskStatus.active,
      );
      expect(task.isOverdue, true);
    });

    test('Task completed tidak dianggap overdue meski deadline lewat', () {
      final task = makeTask(
        deadline: DateTime.now().subtract(const Duration(days: 2)).toUtc(),
        status: TaskStatus.completed,
      );
      expect(task.isOverdue, false);
      expect(task.isCompleted, true);
    });

    test('copyWith menghasilkan task baru dengan field yang diubah', () {
      final original = makeTask(title: 'Judul Asli');
      final updated = original.copyWith(title: 'Judul Baru');

      expect(updated.title, 'Judul Baru');
      expect(updated.id, original.id); // ID tidak berubah
      expect(updated.deadline, original.deadline); // Deadline tidak berubah
    });

    test('Task equality berdasarkan ID', () {
      final task1 = makeTask(id: 'abc', title: 'Task A');
      final task2 = makeTask(id: 'abc', title: 'Task B yang berbeda');
      final task3 = makeTask(id: 'xyz');

      expect(task1, equals(task2)); // Sama karena ID sama
      expect(task1, isNot(equals(task3))); // Beda karena ID beda
    });

    test('Priority enum memiliki label yang benar', () {
      expect(Priority.low.label, 'Rendah');
      expect(Priority.medium.label, 'Sedang');
      expect(Priority.high.label, 'Tinggi');
    });

    test('TaskStatus enum memiliki label yang benar', () {
      expect(TaskStatus.active.label, 'Aktif');
      expect(TaskStatus.completed.label, 'Selesai');
      expect(TaskStatus.overdue.label, 'Overdue');
    });
  });
}
