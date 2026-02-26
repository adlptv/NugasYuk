import 'package:hive_flutter/hive_flutter.dart';

import '../../../domain/entities/task.dart';
import '../../../domain/repositories/task_repository.dart';
import '../models/task_model.dart';
import '../../../core/utils/logger.dart';

/// Implementasi TaskRepository menggunakan Hive.
///
/// Semua operasi database dilakukan di sini.
/// Domain layer tidak tahu apakah datanya dari Hive, SQLite, atau Firebase.
class TaskRepositoryImpl implements TaskRepository {
  static const String _boxName = 'tasks';

  /// Ambil Hive box tasks (sudah dibuka di main.dart)
  Box<TaskModel> get _box => Hive.box<TaskModel>(_boxName);

  @override
  Future<List<Task>> getAllTasks() async {
    try {
      final tasks = _box.values.map((model) => model.toEntity()).toList();
      // Sort by deadline ascending
      tasks.sort((a, b) => a.deadline.compareTo(b.deadline));
      return tasks;
    } catch (e, st) {
      AppLogger.error('❌ Gagal getAllTasks', e, st);
      return [];
    }
  }

  @override
  Future<Task?> getTaskById(String id) async {
    try {
      final models = _box.values.where((m) => m.id == id);
      if (models.isEmpty) return null;
      return models.first.toEntity();
    } catch (e, st) {
      AppLogger.error('❌ Gagal getTaskById: $id', e, st);
      return null;
    }
  }

  @override
  Future<void> addTask(Task task) async {
    try {
      final model = TaskModel.fromEntity(task);
      await _box.put(task.id, model); // key = task.id
    } catch (e, st) {
      AppLogger.error('❌ Gagal addTask: ${task.id}', e, st);
      rethrow;
    }
  }

  @override
  Future<void> updateTask(Task task) async {
    try {
      final model = TaskModel.fromEntity(task);
      await _box.put(task.id, model);
    } catch (e, st) {
      AppLogger.error('❌ Gagal updateTask: ${task.id}', e, st);
      rethrow;
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await _box.delete(id);
    } catch (e, st) {
      AppLogger.error('❌ Gagal deleteTask: $id', e, st);
      rethrow;
    }
  }

  @override
  Future<List<Task>> getActiveTasks() async {
    final all = await getAllTasks();
    return all
        .where((t) => t.status == TaskStatus.active && !t.isOverdue)
        .toList();
  }

  @override
  Future<List<Task>> getCompletedTasks() async {
    final all = await getAllTasks();
    return all.where((t) => t.isCompleted).toList();
  }

  @override
  Future<List<Task>> getOverdueTasks() async {
    final all = await getAllTasks();
    return all.where((t) => t.isOverdue).toList();
  }

  @override
  Future<List<Task>> getTasksByDate(DateTime date) async {
    final all = await getAllTasks();
    final localDate = date.toLocal();
    return all.where((t) {
      final local = t.localDeadline;
      return local.year == localDate.year &&
          local.month == localDate.month &&
          local.day == localDate.day;
    }).toList();
  }

  @override
  Future<List<String>> getAllCourseNames() async {
    final all = await getAllTasks();
    final names =
        all.map((t) => t.courseName).whereType<String>().toSet().toList();
    names.sort();
    return names;
  }
}
