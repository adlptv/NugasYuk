import '../domain/entities/task.dart';

/// PrioritizationService — Menghitung skor urgensi tugas menggunakan kecerdasan buatan (Logic-based AI).
class PrioritizationService {
  /// Mendapatkan rekomendasi tugas teratas (1-3)
  List<Task> getRecommendations(List<Task> tasks, {int limit = 2}) {
    final activeTasks =
        tasks.where((t) => !t.isCompleted && !t.isOverdue).toList();
    if (activeTasks.isEmpty) return [];

    // Sort berdasarkan skor urgensi DESC
    activeTasks.sort((a, b) => calculateScore(b).compareTo(calculateScore(a)));

    return activeTasks.take(limit).toList();
  }

  /// Menghitung skor urgensi tugas (0 - 100+)
  /// Semakin tinggi skor, semakin mendesak untuk dikerjakan.
  double calculateScore(Task task) {
    final now = DateTime.now();
    final hoursToDeadline = task.deadline.difference(now).inHours;

    // 1. Deadline Score (Bobot 40%)
    // Fokus pada 48 jam ke depan (2 hari)
    double deadlineScore = 0;
    if (hoursToDeadline <= 0) {
      deadlineScore = 100;
    } else if (hoursToDeadline < 48) {
      deadlineScore = 100 - (hoursToDeadline * 2).toDouble();
    } else {
      deadlineScore = 10; // Base score untuk tugas jauh
    }

    // 2. Priority Weight (Bobot 30%)
    double priorityScore = 0;
    switch (task.priority) {
      case Priority.high:
        priorityScore = 100;
      case Priority.medium:
        priorityScore = 60;
      case Priority.low:
        priorityScore = 30;
    }

    // 3. Duration Score (Bobot 20%)
    // Menghargai tugas yang butuh waktu lama agar tidak dicicil di akhir
    // Cap di 8 jam (480 menit)
    double durationScore = (task.estimatedDuration.clamp(0, 480) / 480) * 100;

    // 4. Progress Urgency (Bobot 10%)
    // Tugas yang progresnya sedikit tapi deadline mendekat punya urgensi lebih
    double progressUrgency = (100 - task.progress).toDouble();

    // Gabungkan dengan rumus
    final totalScore = (deadlineScore * 0.4) +
        (priorityScore * 0.3) +
        (durationScore * 0.2) +
        (progressUrgency * 0.1);

    return totalScore;
  }

  /// Menghasilkan kalimat alasan rekomendasi
  String getRecommendationReason(Task task) {
    final now = DateTime.now();
    final diff = task.deadline.difference(now);

    String timeStr;
    if (diff.inHours < 1) {
      timeStr = 'kurang dari sejam lagi';
    } else if (diff.inHours < 24) {
      timeStr = '${diff.inHours} jam lagi';
    } else {
      timeStr = '${diff.inDays} hari lagi';
    }

    if (task.priority == Priority.high && diff.inHours < 12) {
      return 'Prioritas tinggi dan deadline kritis ($timeStr). Hajar sekarang!';
    }

    if (task.estimatedDuration > 120 && task.progress < 20) {
      return 'Tugas besar (${task.estimatedDuration} min) tapi belum ada progres signifikan.';
    }

    if (diff.inHours < 6) {
      return 'Waktu hampir habis! Hanya tersisa $timeStr.';
    }

    return 'Deadline mendekat dan ini prioritas ${task.priority.label}.';
  }
}
