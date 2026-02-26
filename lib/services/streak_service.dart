import '../domain/entities/task.dart';
import '../domain/repositories/task_repository.dart';

/// Service untuk mengelola streak dan gamifikasi.
class StreakService {
  final TaskRepository _repository;

  StreakService(this._repository);

  /// Menghitung streak saat ini.
  /// Streak didefinisikan sebagai jumlah hari berturut-turut (sampai hari ini/kemarin)
  /// yang berakhir TANPA ada tugas yang overdue.
  Future<int> calculateCurrentStreak() async {
    final allTasks = await _repository.getAllTasks();
    if (allTasks.isEmpty) return 0;

    // Kelompokkan tugas berdasarkan tanggal deadline (waktu lokal)
    final Map<DateTime, List<Task>> tasksByDate = {};
    for (final task in allTasks) {
      final date = DateTime(
        task.localDeadline.year,
        task.localDeadline.month,
        task.localDeadline.day,
      );
      tasksByDate.putIfAbsent(date, () => []).add(task);
    }

    // Ambil daftar tanggal yang unik dan urutkan terbalik (terbaru ke terlama)
    final sortedDates = tasksByDate.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Mulai cek dari hari ini ke belakang
    DateTime checkDate = today;

    while (true) {
      final tasksOnDate = tasksByDate[checkDate] ?? [];

      // Jika tidak ada tugas pada tanggal tersebut, kita anggap "aman"
      // tapi streak hanya bertambah jika memang ada usaha di hari-hari sebelumnya.
      // Namun agar tidak membingungkan, kita cek apakah ada yang overdue.

      bool hasOverdueOnDate = tasksOnDate.any((t) {
        // Jika sudah lewat deadline dan status aktif, berarti overdue
        return t.status == TaskStatus.active && t.deadline.isBefore(now);
      });

      // Jika ada yang overdue, streak putus
      if (hasOverdueOnDate) break;

      // Jika hari ini belum ada tugas/belum selesai, streak tetap lanjut dari kemarin
      // Tapi jika ada tugas dan semua selesai (atau tidak ada tugas), streak lanjut.

      // Syarat streak lanjut: Tidak ada overdue.
      // Kita stop jika gap hari terlalu jauh tanpa tugas?
      // Biasanya streak game tetap lanjut meskipun libur.

      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));

      // Batas aman record (misal max 365 hari atau sampai data habis)
      if (streak > 365 ||
          checkDate
              .isBefore(sortedDates.last.subtract(const Duration(days: 1)))) {
        break;
      }
    }

    return streak;
  }

  /// Mendapatkan info lengkap streak termasuk badges.
  Future<StreakInfo> getStreakInfo() async {
    final streak = await calculateCurrentStreak();
    final badges = <Badge>[];

    if (streak >= 3) {
      badges.add(Badge(
        name: 'Konsisten',
        description: '3 hari tanpa telat!',
        iconPath: 'streak_3',
      ));
    }
    if (streak >= 7) {
      badges.add(Badge(
        name: 'Disiplin',
        description: '7 hari tanpa telat!',
        iconPath: 'streak_7',
      ));
    }
    if (streak >= 30) {
      badges.add(Badge(
        name: 'Legenda',
        description: '30 hari tanpa telat!',
        iconPath: 'streak_30',
      ));
    }

    return StreakInfo(streakCount: streak, earnedBadges: badges);
  }
}

class StreakInfo {
  final int streakCount;
  final List<Badge> earnedBadges;

  StreakInfo({required this.streakCount, required this.earnedBadges});
}

class Badge {
  final String name;
  final String description;
  final String iconPath;

  Badge(
      {required this.name, required this.description, required this.iconPath});
}
