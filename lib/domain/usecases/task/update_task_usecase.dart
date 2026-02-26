import '../../entities/task.dart';
import '../../repositories/task_repository.dart';
import '../../../services/notification_service.dart';
import '../../../core/utils/logger.dart';

/// Use Case: Update tugas yang sudah ada.
/// Juga me-reschedule notifikasi jika deadline berubah.
class UpdateTaskUseCase {
  final TaskRepository _repository;
  final NotificationService _notificationService;

  UpdateTaskUseCase({
    required TaskRepository repository,
    required NotificationService notificationService,
  })  : _repository = repository,
        _notificationService = notificationService;

  Future<Task> execute({
    required Task original,
    required String title,
    required DateTime deadline,
    String? courseName,
    Priority? priority,
    String? notes,
    RepeatInterval? repeatInterval,
    List<String>? tags,
    bool? isGroupTask,
    int? estimatedDuration,
    int? progress,
    List<String>? attachmentPaths,
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) throw ArgumentError('Judul tidak boleh kosong');

    final now = DateTime.now().toUtc();
    final utcDeadline = deadline.toUtc();

    // Deadline validasi hanya jika berubah dari original
    if (utcDeadline != original.deadline) {
      final minDeadline = now.add(const Duration(minutes: 30));
      if (utcDeadline.isBefore(minDeadline)) {
        throw ArgumentError('Deadline harus lebih dari 30 menit dari sekarang');
      }
    }

    final updated = original.copyWith(
      title: trimmedTitle,
      courseName:
          courseName?.trim().isEmpty == true ? null : courseName?.trim(),
      deadline: utcDeadline,
      priority: priority ?? original.priority,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      attachmentPaths: attachmentPaths ?? original.attachmentPaths,
      repeatInterval: repeatInterval ?? original.repeatInterval,
      tags: tags ?? original.tags,
      isGroupTask: isGroupTask ?? original.isGroupTask,
      estimatedDuration: estimatedDuration ?? original.estimatedDuration,
      progress: progress ?? original.progress,
      updatedAt: now,
    );

    await _repository.updateTask(updated);
    AppLogger.info('✅ Task diupdate: ${updated.id}');

    // Re-schedule notifikasi (cancel lama + buat baru)
    try {
      await _notificationService.cancelTaskNotifications(original.id);
      if (!updated.isCompleted) {
        await _notificationService.scheduleTaskNotifications(updated);
      }
    } catch (e) {
      AppLogger.error('⚠️ Gagal re-schedule notifikasi', e);
    }

    return updated;
  }
}
