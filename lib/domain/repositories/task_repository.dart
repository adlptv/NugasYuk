import '../entities/task.dart';

/// Kontrak/interface untuk TaskRepository.
///
/// Use cases di domain layer hanya bergantung pada interface ini,
/// bukan pada implementasi konkret (Hive, Firebase, dll).
/// Ini yang memungkinkan migrasi ke Firebase tanpa breaking changes.
abstract class TaskRepository {
  /// Ambil semua tugas, diurutkan berdasarkan deadline (asc)
  Future<List<Task>> getAllTasks();

  /// Ambil tugas berdasarkan ID — null jika tidak ditemukan
  Future<Task?> getTaskById(String id);

  /// Simpan tugas baru
  Future<void> addTask(Task task);

  /// Update tugas yang sudah ada
  Future<void> updateTask(Task task);

  /// Hapus tugas berdasarkan ID
  Future<void> deleteTask(String id);

  /// Ambil tugas yang aktif (belum selesai & belum overdue)
  Future<List<Task>> getActiveTasks();

  /// Ambil tugas yang sudah selesai
  Future<List<Task>> getCompletedTasks();

  /// Ambil tugas yang overdue
  Future<List<Task>> getOverdueTasks();

  /// Ambil tugas untuk tanggal tertentu (untuk kalender)
  Future<List<Task>> getTasksByDate(DateTime date);

  /// Ambil semua nama mata kuliah unik (untuk autocomplete)
  Future<List<String>> getAllCourseNames();
}
