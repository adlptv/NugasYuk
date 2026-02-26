import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../domain/entities/task.dart';
import '../domain/repositories/task_repository.dart';

/// Service untuk melakukan backup dan restore data tugas.
class BackupService {
  final TaskRepository _taskRepository;

  BackupService(this._taskRepository);

  /// Mengekspor semua tugas ke file JSON dan membagikannya.
  Future<void> exportToBackup() async {
    final tasks = await _taskRepository.getAllTasks();

    // Konversi entities ke Map
    final tasksJson = tasks.map((t) {
      // Kita pakai TaskModel untuk helper konversi ke JSON jika ada
      // Tapi karena kita tidak pakai json_serializable, kita buat manual
      return {
        'id': t.id,
        'title': t.title,
        'courseName': t.courseName,
        'deadline': t.deadline.toIso8601String(),
        'priority': t.priority.index,
        'notes': t.notes,
        'status': t.status.index,
        'completedAt': t.completedAt?.toIso8601String(),
        'repeatInterval': t.repeatInterval.index,
        'createdAt': t.createdAt.toIso8601String(),
        'updatedAt': t.updatedAt.toIso8601String(),
      };
    }).toList();

    final jsonString = const JsonEncoder.withIndent('  ').convert({
      'app': 'TugasPintar',
      'version': '1.0.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'tasks': tasksJson,
    });

    // Simpan ke file sementara
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/TugasPintar_Backup.json');
    await file.writeAsString(jsonString);

    // Bagikan file
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'Backup Data TugasPintar',
    );
  }

  /// Mengimpor tugas dari string JSON.
  Future<int> importFromBackup(String jsonContent) async {
    final data = jsonDecode(jsonContent);
    if (data['app'] != 'TugasPintar') {
      throw const FormatException('File bukan format backup TugasPintar');
    }

    final List tasksData = data['tasks'] ?? [];
    int successCount = 0;

    for (final t in tasksData) {
      try {
        final task = Task(
          id: t['id'],
          title: t['title'],
          courseName: t['courseName'],
          deadline: DateTime.parse(t['deadline']),
          priority: Priority.values[t['priority'] ?? 1],
          notes: t['notes'],
          status: TaskStatus.values[t['status'] ?? 0],
          completedAt: t['completedAt'] != null
              ? DateTime.parse(t['completedAt'])
              : null,
          repeatInterval: RepeatInterval.values[t['repeatInterval'] ?? 0],
          createdAt: DateTime.parse(
              t['createdAt'] ?? DateTime.now().toIso8601String()),
          updatedAt: DateTime.parse(
              t['updatedAt'] ?? DateTime.now().toIso8601String()),
        );

        await _taskRepository.addTask(task);
        successCount++;
      } catch (e) {
        // Lewati yang gagal
        continue;
      }
    }

    return successCount;
  }
}
