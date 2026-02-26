import '../domain/repositories/task_repository.dart';
import '../domain/repositories/schedule_repository.dart';

/// Service untuk mendeteksi bentrok antara deadline dan jadwal kuliah.
class ConflictService {
  final TaskRepository _taskRepository;
  final ScheduleRepository _scheduleRepository;

  ConflictService(this._taskRepository, this._scheduleRepository);

  /// Mengevaluasi apakah suatu tanggal memiliki potensi bentrok/kepadatan tinggi.
  ///
  /// Returns: String? berisi pesan warning jika ada bentrok, null jika aman.
  Future<String?> checkConflict(DateTime date) async {
    final tasks = await _taskRepository.getTasksByDate(date);

    // dayOfWeek di DateTime: 1=Senin, 7=Minggu
    final schedules = await _scheduleRepository.getSchedulesByDay(date.weekday);

    final activeTasks = tasks.where((t) => !t.isCompleted).toList();

    if (activeTasks.length >= 3) {
      return '⚠️ Ada ${activeTasks.length} deadline di hari ini! Harap cicil tugasmu.';
    }

    if (activeTasks.isNotEmpty && schedules.length >= 2) {
      return '⚠️ Kamu punya deadline hari ini padahal ada ${schedules.length} kelas. Hati-hati bentrok!';
    }

    return null;
  }

  /// Mendapatkan ringkasan kepadatan untuk minggu ini.
  Future<Map<DateTime, String>> getWeeklyConflictReport() async {
    final report = <DateTime, String>{};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (int i = 0; i < 7; i++) {
      final date = today.add(Duration(days: i));
      final warning = await checkConflict(date);
      if (warning != null) {
        report[date] = warning;
      }
    }
    return report;
  }
}
