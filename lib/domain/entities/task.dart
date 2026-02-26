import 'package:flutter/material.dart';

/// Enum prioritas tugas.
enum Priority {
  low,
  medium,
  high;

  /// Label dalam Bahasa Indonesia
  String get label {
    switch (this) {
      case Priority.low:
        return 'Rendah';
      case Priority.medium:
        return 'Sedang';
      case Priority.high:
        return 'Tinggi';
    }
  }

  /// Warna semantik untuk setiap prioritas
  Color get color {
    switch (this) {
      case Priority.low:
        return const Color(0xFF4CAF50);
      case Priority.medium:
        return const Color(0xFFFF9800);
      case Priority.high:
        return const Color(0xFFF44336);
    }
  }

  /// Urutan numerik untuk sorting
  int get order {
    switch (this) {
      case Priority.low:
        return 0;
      case Priority.medium:
        return 1;
      case Priority.high:
        return 2;
    }
  }
}

/// Enum status tugas.
enum TaskStatus {
  active,
  completed,
  overdue;

  String get label {
    switch (this) {
      case TaskStatus.active:
        return 'Aktif';
      case TaskStatus.completed:
        return 'Selesai';
      case TaskStatus.overdue:
        return 'Overdue';
    }
  }
}

/// Enum interval pengulangan tugas.
enum RepeatInterval {
  none,
  daily,
  weekly,
  biweekly,
  monthly;

  String get label {
    switch (this) {
      case RepeatInterval.none:
        return 'Tidak berulang';
      case RepeatInterval.daily:
        return 'Harian';
      case RepeatInterval.weekly:
        return 'Mingguan';
      case RepeatInterval.biweekly:
        return '2 Minggu';
      case RepeatInterval.monthly:
        return 'Bulanan';
    }
  }

  /// Hitung deadline berikutnya dari deadline saat ini
  DateTime? nextDeadline(DateTime current) {
    switch (this) {
      case RepeatInterval.none:
        return null;
      case RepeatInterval.daily:
        return current.add(const Duration(days: 1));
      case RepeatInterval.weekly:
        return current.add(const Duration(days: 7));
      case RepeatInterval.biweekly:
        return current.add(const Duration(days: 14));
      case RepeatInterval.monthly:
        return DateTime(current.year, current.month + 1, current.day,
            current.hour, current.minute);
    }
  }
}

/// Entity Task — Pure Dart class, tidak bergantung pada framework/library apa pun.
///
/// Merupakan representasi domain dari sebuah tugas mahasiswa.
/// Field waktu SELALU disimpan dalam UTC, ditampilkan dalam local time.
class Task {
  /// Unique ID (UUID v4)
  final String id;

  /// Judul tugas — wajib, tidak boleh kosong
  final String title;

  /// Nama mata kuliah — opsional
  final String? courseName;

  /// Deadline tugas dalam UTC
  final DateTime deadline;

  /// Prioritas: low / medium / high
  final Priority priority;

  /// Catatan tambahan — opsional
  final String? notes;

  /// Path foto lampiran (disimpan di app directory, offline)
  final List<String> attachmentPaths;

  /// Status tugas — active / completed / overdue
  final TaskStatus status;

  /// Waktu diselesaikan (UTC) — null jika belum selesai
  final DateTime? completedAt;

  /// Interval pengulangan tugas
  final RepeatInterval repeatInterval;

  /// Daftar tag (misal: "Praktikum", "Laporan", "Kelompok")
  final List<String> tags;

  /// Apakah ini tugas kelompok (Shared Task)
  final bool isGroupTask;

  /// Estimasi durasi pengerjaan dalam menit
  final int estimatedDuration;

  /// Progres pengerjaan (0 - 100)
  final int progress;

  /// Waktu dibuat (UTC)
  final DateTime createdAt;

  /// Waktu terakhir diupdate (UTC)
  final DateTime updatedAt;

  const Task({
    required this.id,
    required this.title,
    this.courseName,
    required this.deadline,
    this.priority = Priority.medium,
    this.notes,
    this.attachmentPaths = const [],
    this.status = TaskStatus.active,
    this.completedAt,
    this.repeatInterval = RepeatInterval.none,
    this.tags = const [],
    this.isGroupTask = false,
    this.estimatedDuration = 60, // Default 1 jam
    this.progress = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Apakah task punya foto lampiran
  bool get hasAttachments => attachmentPaths.isNotEmpty;

  /// Jumlah foto lampiran
  int get attachmentCount => attachmentPaths.length;

  /// Apakah task sudah overdue (deadline lewat & belum selesai)
  bool get isOverdue =>
      status == TaskStatus.active &&
      deadline.toLocal().isBefore(DateTime.now());

  /// Apakah task sudah selesai
  bool get isCompleted => status == TaskStatus.completed;

  /// Apakah task diselesaikan setelah deadline (terlambat)
  bool get isLateCompletion =>
      isCompleted && completedAt != null && completedAt!.isAfter(deadline);

  /// Apakah task berulang
  bool get isRepeating => repeatInterval != RepeatInterval.none;

  /// Deadline dalam waktu lokal
  DateTime get localDeadline => deadline.toLocal();

  /// Buat salinan task dengan field yang diubah (immutable update pattern)
  Task copyWith({
    String? id,
    String? title,
    String? courseName,
    DateTime? deadline,
    Priority? priority,
    String? notes,
    List<String>? attachmentPaths,
    TaskStatus? status,
    DateTime? completedAt,
    RepeatInterval? repeatInterval,
    List<String>? tags,
    bool? isGroupTask,
    int? estimatedDuration,
    int? progress,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      courseName: courseName ?? this.courseName,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      notes: notes ?? this.notes,
      attachmentPaths: attachmentPaths ?? this.attachmentPaths,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      repeatInterval: repeatInterval ?? this.repeatInterval,
      tags: tags ?? this.tags,
      isGroupTask: isGroupTask ?? this.isGroupTask,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Task && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Task(id: $id, title: $title, deadline: $deadline, status: $status)';
}
