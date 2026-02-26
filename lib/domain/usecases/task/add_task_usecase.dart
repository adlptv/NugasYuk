import 'package:uuid/uuid.dart';

import '../../entities/task.dart';
import '../../repositories/task_repository.dart';
import '../../../services/notification_service.dart';
import '../../../core/utils/logger.dart';

/// Use Case: Tambah tugas baru.
///
/// Melakukan:
/// 1. Validasi input
/// 2. Generate ID unik
/// 3. Simpan ke repository
/// 4. Schedule notifikasi
class AddTaskUseCase {
  final TaskRepository _repository;
  final NotificationService _notificationService;
  static const _uuid = Uuid();

  AddTaskUseCase({
    required TaskRepository repository,
    required NotificationService notificationService,
  })  : _repository = repository,
        _notificationService = notificationService;

  /// Eksekusi use case.
  ///
  /// [title]: Judul tugas (wajib tidak kosong)
  /// [deadline]: Deadline dalam UTC (wajib > sekarang + 30 menit)
  /// [courseName]: Nama mata kuliah (opsional)
  /// [priority]: Prioritas default Medium
  /// [notes]: Catatan (opsional)
  ///
  /// Returns: [Task] yang sudah disimpan
  /// Throws: [ArgumentError] jika validasi gagal
  Future<Task> execute({
    required String title,
    required DateTime deadline,
    String? courseName,
    Priority priority = Priority.medium,
    String? notes,
    RepeatInterval repeatInterval = RepeatInterval.none,
    List<String> tags = const [],
    bool isGroupTask = false,
    int estimatedDuration = 60,
    int progress = 0,
    List<String> attachmentPaths = const [],
  }) async {
    // --- Validasi ---
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      throw ArgumentError('Judul tugas tidak boleh kosong');
    }

    final now = DateTime.now().toUtc();
    final utcDeadline = deadline.toUtc();
    final minDeadline = now.add(const Duration(minutes: 30));

    if (utcDeadline.isBefore(minDeadline)) {
      throw ArgumentError('Deadline harus lebih dari 30 menit dari sekarang');
    }

    // --- Buat entity ---
    final task = Task(
      id: _uuid.v4(),
      title: trimmedTitle,
      courseName:
          courseName?.trim().isEmpty == true ? null : courseName?.trim(),
      deadline: utcDeadline,
      priority: priority,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      attachmentPaths: List.from(attachmentPaths),
      status: TaskStatus.active,
      repeatInterval: repeatInterval,
      tags: tags,
      isGroupTask: isGroupTask,
      estimatedDuration: estimatedDuration,
      progress: progress,
      createdAt: DateTime.now().toUtc(),
      updatedAt: now,
    );

    // --- Simpan ke repository ---
    await _repository.addTask(task);
    AppLogger.info('✅ Task berhasil disimpan: ${task.id} - ${task.title}');

    // --- Schedule notifikasi (fire & forget — tidak perlu await di UI) ---
    try {
      await _notificationService.scheduleTaskNotifications(task);
      AppLogger.info('✅ Notifikasi terjadwal untuk task: ${task.id}');
    } catch (e) {
      // Notif gagal tidak boleh gagalkan simpan task
      AppLogger.error('⚠️ Notifikasi gagal dijadwalkan', e);
    }

    return task;
  }
}
