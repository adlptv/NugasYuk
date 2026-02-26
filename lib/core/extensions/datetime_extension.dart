import 'package:intl/intl.dart';

/// Extension methods untuk DateTime agar lebih mudah digunakan
/// di seluruh aplikasi TugasPintar.
extension DateTimeExtension on DateTime {
  /// Format untuk tampilan deadline di UI: "Kamis, 28 Feb 2026 pukul 23:59"
  String get deadlineDisplay {
    return DateFormat("EEEE, d MMM yyyy 'pukul' HH:mm", 'id_ID').format(this);
  }

  /// Format pendek: "28 Feb 2026"
  String get shortDate {
    return DateFormat('d MMM yyyy', 'id_ID').format(this);
  }

  /// Format untuk notification body: "28 Feb pukul 23:59"
  String get notifDisplay {
    return DateFormat("d MMM 'pukul' HH:mm", 'id_ID').format(this);
  }

  /// Cek apakah sudah overdue (deadline sudah lewat dan belum selesai)
  bool get isOverdue => isBefore(DateTime.now());

  /// Hitung sisa waktu sebagai string deskriptif
  /// Contoh: "3 hari lagi", "2 jam lagi", "Overdue 1 hari"
  String get countdownText {
    final now = DateTime.now();
    final diff = difference(now);

    if (diff.isNegative) {
      final overdueDiff = now.difference(this);
      if (overdueDiff.inDays > 0) return 'Overdue ${overdueDiff.inDays} hari';
      if (overdueDiff.inHours > 0) return 'Overdue ${overdueDiff.inHours} jam';
      return 'Baru saja terlewat';
    }

    if (diff.inDays >= 1) return '${diff.inDays} hari lagi';
    if (diff.inHours >= 1) return '${diff.inHours} jam lagi';
    if (diff.inMinutes >= 1) return '${diff.inMinutes} menit lagi';
    return 'Dalam beberapa detik';
  }

  /// Apakah deadline dalam 3 hari ke depan (zona warning)
  bool get isWithin3Days {
    final now = DateTime.now();
    final threshold = now.add(const Duration(days: 3));
    return isAfter(now) && isBefore(threshold);
  }

  /// Apakah deadline dalam 1 hari ke depan (zona danger)
  bool get isWithin1Day {
    final now = DateTime.now();
    final threshold = now.add(const Duration(days: 1));
    return isAfter(now) && isBefore(threshold);
  }

  /// Ambil DateTime pada awal hari (00:00:00)
  DateTime get startOfDay => DateTime(year, month, day);

  /// Ambil DateTime pada akhir hari (23:59:59)
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59);
}
