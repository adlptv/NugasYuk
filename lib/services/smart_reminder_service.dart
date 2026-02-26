import '../domain/entities/task.dart';
import '../domain/repositories/task_repository.dart';

/// Service untuk menganalisis perilaku user dan menentukan strategi reminder.
class SmartReminderService {
  final TaskRepository _repository;

  SmartReminderService(this._repository);

  /// Menghitung skor "keterlambatan" user (0.0 - 1.0).
  /// Dihitung dari persentase tugas yang diselesaikan terlambat atau yang saat ini overdue.
  Future<double> calculateLateScore() async {
    final allTasks = await _repository.getAllTasks();
    if (allTasks.isEmpty) return 0.0;

    final completedTasks = allTasks.where((t) => t.isCompleted).toList();
    final overdueTasks = allTasks.where((t) => t.isOverdue).toList();

    if (completedTasks.isEmpty && overdueTasks.isEmpty) return 0.0;

    int lateCount = overdueTasks.length;
    for (final task in completedTasks) {
      if (task.isLateCompletion) {
        lateCount++;
      }
    }

    // Hitung rasio terhadap total tugas yang relevan (selesai + overdue)
    final totalRelevant = completedTasks.length + overdueTasks.length;
    return (lateCount / totalRelevant).clamp(0.0, 1.0);
  }

  /// Mendapatkan daftar durasi pengingat tambahan berdasarkan prioritas dan behavior.
  /// Menghasilkan list Duration yang merepresentasikan waktu SEBELUM deadline.
  Future<List<Duration>> getSmartOffsets(Task task) async {
    final List<Duration> offsets = [];
    final lateScore = await calculateLateScore();

    // 1. Logika Prioritas (High priority = pengingat lebih awal)
    if (task.priority == Priority.high) {
      offsets.add(const Duration(hours: 12)); // H-12 jam
    }

    // 2. Logika Adaptive (User sering telat = pengingat lebih agresif)
    if (lateScore > 0.2) {
      offsets.add(const Duration(hours: 6)); // Tambah H-6 jam
    }

    if (lateScore > 0.5) {
      offsets.add(const Duration(hours: 3)); // Tambah H-3 jam
      offsets.add(const Duration(hours: 1)); // Tambah H-1 jam
    }

    if (lateScore > 0.8) {
      offsets.add(const Duration(minutes: 30)); // Tambah H-30 menit
      offsets.add(
          const Duration(minutes: 15)); // Tambah H-15 menit (Super Agresif!)
    }

    return offsets.toSet().toList(); // Unik saja
  }
}
