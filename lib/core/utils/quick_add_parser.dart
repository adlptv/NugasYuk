import 'package:intl/intl.dart';

/// Hasil parsing teks Quick Add.
///
/// Berisi judul tugas, tanggal deadline (jika terdeteksi),
/// dan teks original mentah.
class QuickAddResult {
  /// Judul tugas yang sudah di-extract dari input
  final String title;

  /// Deadline yang berhasil di-parse (null jika tidak ditemukan)
  final DateTime? deadline;

  /// Teks mentah yang diinput user
  final String rawInput;

  /// Apakah deadline berhasil di-detect
  bool get hasDeadline => deadline != null;

  const QuickAddResult({
    required this.title,
    this.deadline,
    required this.rawInput,
  });

  @override
  String toString() =>
      'QuickAddResult(title: $title, deadline: $deadline, raw: $rawInput)';
}

/// Parser untuk fitur Quick Add.
///
/// Mendukung format natural bahasa Indonesia:
/// - "Makalah Pancasila dikumpul Jumat 17.00"
/// - "Tugas Fisika deadline besok 23:59"
/// - "Laporan PKL tanggal 28 Februari 14.00"
/// - "Essay Sosiologi 15 Maret"
/// - "Kumpul PR Kalkulus lusa"
/// - "Presentasi minggu depan"
class QuickAddParser {
  // Map nama hari Indonesia → weekday number (Monday=1 ... Sunday=7)
  static const _dayMap = {
    'senin': DateTime.monday,
    'selasa': DateTime.tuesday,
    'rabu': DateTime.wednesday,
    'kamis': DateTime.thursday,
    'jumat': DateTime.friday,
    'sabtu': DateTime.saturday,
    'minggu': DateTime.sunday,
  };

  // Map nama bulan Indonesia → month number
  static const _monthMap = {
    'januari': 1,
    'jan': 1,
    'februari': 2,
    'feb': 2,
    'maret': 3,
    'mar': 3,
    'april': 4,
    'apr': 4,
    'mei': 5,
    'juni': 6,
    'jun': 6,
    'juli': 7,
    'jul': 7,
    'agustus': 8,
    'agu': 8,
    'ags': 8,
    'september': 9,
    'sep': 9,
    'sept': 9,
    'oktober': 10,
    'okt': 10,
    'november': 11,
    'nov': 11,
    'desember': 12,
    'des': 12,
  };

  // Keywords yang menandakan bagian tanggal dimulai
  static final _dateKeywords = RegExp(
    r'\b(dikumpul|dikumpulkan|deadline|tenggat|kumpul|batas|sebelum|paling\s+lambat|tanggal|tgl|hari|besok|lusa|minggu\s+depan)\b',
    caseSensitive: false,
  );

  /// Parse teks input menjadi [QuickAddResult].
  ///
  /// Algoritma:
  /// 1. Cari keyword pemisah (dikumpul, deadline, tanggal, dll)
  /// 2. Bagian sebelum keyword = judul
  /// 3. Bagian sesudah keyword = info tanggal → parse
  /// 4. Jika tidak ada keyword, coba cari pattern tanggal langsung
  static QuickAddResult parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return QuickAddResult(title: '', rawInput: input);
    }

    String title = trimmed;
    DateTime? deadline;

    // 1. Coba cari keyword pemisah
    final keywordMatch = _dateKeywords.firstMatch(trimmed.toLowerCase());

    if (keywordMatch != null) {
      final keywordStart = keywordMatch.start;

      // Judul = bagian sebelum keyword
      final titlePart = trimmed.substring(0, keywordStart).trim();

      // Info tanggal = keyword + bagian sesudah
      final datePart = trimmed.substring(keywordStart).trim();

      if (titlePart.isNotEmpty) {
        title = titlePart;
      }

      // Parse bagian tanggal
      deadline = _parseDatePart(datePart);
    }

    // 2. Jika tidak ada keyword, coba parse tanggal langsung dari akhir teks
    if (deadline == null) {
      final directResult = _tryDirectDateParse(trimmed);
      if (directResult != null) {
        title = directResult.$1;
        deadline = directResult.$2;
      }
    }

    // 3. Bersihkan judul
    title = _cleanTitle(title);

    return QuickAddResult(
      title: title,
      deadline: deadline,
      rawInput: trimmed,
    );
  }

  /// Parse bagian teks yang berisi info tanggal.
  static DateTime? _parseDatePart(String datePart) {
    final lower = datePart.toLowerCase().trim();
    final now = DateTime.now();

    // --- "besok" ---
    if (lower.contains('besok')) {
      final tomorrow = now.add(const Duration(days: 1));
      final time = _extractTime(datePart);
      return DateTime(
        tomorrow.year,
        tomorrow.month,
        tomorrow.day,
        time?.$1 ?? 23,
        time?.$2 ?? 59,
      );
    }

    // --- "lusa" ---
    if (lower.contains('lusa')) {
      final dayAfter = now.add(const Duration(days: 2));
      final time = _extractTime(datePart);
      return DateTime(
        dayAfter.year,
        dayAfter.month,
        dayAfter.day,
        time?.$1 ?? 23,
        time?.$2 ?? 59,
      );
    }

    // --- "minggu depan" ---
    if (lower.contains('minggu depan')) {
      final nextWeek = now.add(const Duration(days: 7));
      final time = _extractTime(datePart);
      return DateTime(
        nextWeek.year,
        nextWeek.month,
        nextWeek.day,
        time?.$1 ?? 23,
        time?.$2 ?? 59,
      );
    }

    // --- Nama hari (Senin, Selasa, ...) ---
    for (final entry in _dayMap.entries) {
      if (lower.contains(entry.key)) {
        final targetDay = _nextWeekday(entry.value);
        final time = _extractTime(datePart);
        return DateTime(
          targetDay.year,
          targetDay.month,
          targetDay.day,
          time?.$1 ?? 23,
          time?.$2 ?? 59,
        );
      }
    }

    // --- Tanggal + Bulan: "28 Februari", "15 Mar" ---

    for (final monthEntry in _monthMap.entries) {
      final pattern = RegExp(
        r'(\d{1,2})\s+' + monthEntry.key,
        caseSensitive: false,
      );
      final match = pattern.firstMatch(lower);
      if (match != null) {
        final day = int.parse(match.group(1)!);
        final month = monthEntry.value;
        var year = now.year;

        // Jika bulan sudah lewat tahun ini, pake tahun depan
        if (month < now.month || (month == now.month && day < now.day)) {
          year++;
        }

        final time = _extractTime(datePart);
        return DateTime(
          year,
          month,
          day,
          time?.$1 ?? 23,
          time?.$2 ?? 59,
        );
      }
    }

    // --- Tanggal saja: "tanggal 28" atau "tgl 15" ---
    final dateOnlyMatch = RegExp(
      r'(?:tanggal|tgl)\s+(\d{1,2})',
      caseSensitive: false,
    ).firstMatch(lower);
    if (dateOnlyMatch != null) {
      final day = int.parse(dateOnlyMatch.group(1)!);
      var month = now.month;
      var year = now.year;

      // Jika tanggal sudah lewat bulan ini, pake bulan depan
      if (day <= now.day) {
        month++;
        if (month > 12) {
          month = 1;
          year++;
        }
      }

      final time = _extractTime(datePart);
      return DateTime(
        year,
        month,
        day,
        time?.$1 ?? 23,
        time?.$2 ?? 59,
      );
    }

    // --- Format tanggal: dd/MM, dd-MM-yyyy ---
    final slashDateMatch = RegExp(
      r'(\d{1,2})[/\-](\d{1,2})(?:[/\-](\d{2,4}))?',
    ).firstMatch(datePart);
    if (slashDateMatch != null) {
      final day = int.parse(slashDateMatch.group(1)!);
      final month = int.parse(slashDateMatch.group(2)!);
      var year = now.year;
      if (slashDateMatch.group(3) != null) {
        year = int.parse(slashDateMatch.group(3)!);
        if (year < 100) year += 2000;
      } else if (month < now.month || (month == now.month && day < now.day)) {
        year++;
      }

      final time = _extractTime(datePart);
      return DateTime(
        year,
        month,
        day,
        time?.$1 ?? 23,
        time?.$2 ?? 59,
      );
    }

    // Fallback: coba extract time saja, gunakan hari ini
    final timeOnly = _extractTime(datePart);
    if (timeOnly != null) {
      var result = DateTime(
        now.year,
        now.month,
        now.day,
        timeOnly.$1,
        timeOnly.$2,
      );
      // Jika sudah lewat, berarti besok
      if (result.isBefore(now)) {
        result = result.add(const Duration(days: 1));
      }
      return result;
    }

    return null;
  }

  /// Extract jam:menit dari teks.
  /// Mendukung: "17.00", "17:00", "5pm", "jam 5 sore", "pukul 14.30"
  static (int, int)? _extractTime(String text) {
    final lower = text.toLowerCase();

    // Format: HH.MM atau HH:MM
    final timeMatch = RegExp(r'(\d{1,2})[.:](\d{2})').firstMatch(text);
    if (timeMatch != null) {
      final hour = int.parse(timeMatch.group(1)!);
      final minute = int.parse(timeMatch.group(2)!);
      if (hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59) {
        return (hour, minute);
      }
    }

    // "jam X sore/malam" → +12
    final jamMatch = RegExp(
      r'(?:jam|pukul)\s+(\d{1,2})(?:\s+(pagi|siang|sore|malam))?',
      caseSensitive: false,
    ).firstMatch(lower);
    if (jamMatch != null) {
      var hour = int.parse(jamMatch.group(1)!);
      final period = jamMatch.group(2);
      if (period == 'sore' || period == 'malam') {
        if (hour < 12) hour += 12;
      } else if (period == 'pagi' && hour == 12) {
        hour = 0;
      }
      return (hour, 0);
    }

    return null;
  }

  /// Cari hari berikutnya yang sesuai weekday.
  /// Jika hari ini == weekday target, return minggu depan.
  static DateTime _nextWeekday(int weekday) {
    final now = DateTime.now();
    var daysAhead = weekday - now.weekday;
    if (daysAhead <= 0) daysAhead += 7;
    return now.add(Duration(days: daysAhead));
  }

  /// Coba parse tanggal langsung dari akhir teks (tanpa keyword).
  /// Return (title, deadline) jika berhasil.
  static (String, DateTime)? _tryDirectDateParse(String text) {
    // Cek apakah diakhiri dengan nama hari + waktu
    for (final entry in _dayMap.entries) {
      // Pattern: "... Jumat 17.00" atau "... Jumat"
      final pattern = RegExp(
        '(.+?)\\s+${entry.key}(?:\\s+(\\d{1,2}[.:](\\d{2})))?\\s*\$',
        caseSensitive: false,
      );
      final match = pattern.firstMatch(text);
      if (match != null) {
        final titlePart = match.group(1)!.trim();
        final targetDay = _nextWeekday(entry.value);
        final time = _extractTime(text);
        final deadline = DateTime(
          targetDay.year,
          targetDay.month,
          targetDay.day,
          time?.$1 ?? 23,
          time?.$2 ?? 59,
        );
        return (titlePart, deadline);
      }
    }

    // Cek pattern: "... tanggal/dd bulan"
    for (final monthEntry in _monthMap.entries) {
      final pattern = RegExp(
        '(.+?)\\s+(\\d{1,2})\\s+${monthEntry.key}(?:\\s+(\\d{1,2}[.:](\\d{2})))?\\s*\$',
        caseSensitive: false,
      );
      final match = pattern.firstMatch(text);
      if (match != null) {
        final titlePart = match.group(1)!.trim();
        final day = int.parse(match.group(2)!);
        final month = monthEntry.value;
        final now = DateTime.now();
        var year = now.year;
        if (month < now.month || (month == now.month && day < now.day)) {
          year++;
        }
        final time = _extractTime(text);
        final deadline = DateTime(
          year,
          month,
          day,
          time?.$1 ?? 23,
          time?.$2 ?? 59,
        );
        return (titlePart, deadline);
      }
    }

    return null;
  }

  /// Bersihkan judul dari artefak parsing.
  static String _cleanTitle(String title) {
    // Hapus trailing punctuation & whitespace
    var cleaned = title.replaceAll(RegExp(r'[\s,\-–—]+$'), '').trim();

    // Capitalize first letter
    if (cleaned.isNotEmpty) {
      cleaned = cleaned[0].toUpperCase() + cleaned.substring(1);
    }

    return cleaned;
  }

  /// Format deadline hasil parse untuk preview.
  static String formatDeadlinePreview(DateTime deadline) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final deadlineDate = DateTime(
      deadline.year,
      deadline.month,
      deadline.day,
    );

    final diff = deadlineDate.difference(today).inDays;
    final timeStr = DateFormat('HH:mm').format(deadline);

    if (diff == 0) return 'Hari ini, $timeStr';
    if (diff == 1) return 'Besok, $timeStr';
    if (diff == 2) return 'Lusa, $timeStr';

    // Nama hari Indonesia
    const dayNames = [
      '',
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];

    if (diff <= 7) {
      return '${dayNames[deadline.weekday]}, ${DateFormat('d MMM').format(deadline)} $timeStr';
    }

    return '${DateFormat('d MMMM yyyy').format(deadline)}, $timeStr';
  }
}
