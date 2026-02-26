import '../../entities/task.dart';
import '../../repositories/task_repository.dart';
import '../../../services/notification_service.dart';
import '../../../core/utils/logger.dart';
import 'package:uuid/uuid.dart';

/// Use Case: Tandai tugas sebagai selesai.
class CompleteTaskUseCase {
  final TaskRepository _repository;
  final NotificationService _notificationService;

  CompleteTaskUseCase({
    required TaskRepository repository,
    required NotificationService notificationService,
  })  : _repository = repository,
        _notificationService = notificationService;

  Future<Task> execute(Task task) async {
    if (task.isCompleted) {
      AppLogger.warning('Task sudah selesai: ${task.id}');
      return task;
    }

    final completed = task.copyWith(
      status: TaskStatus.completed,
      completedAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );

    await _repository.updateTask(completed);

    // --- REPEAT TASK LOGIC ---
    if (task.repeatInterval != RepeatInterval.none) {
      final nextDeadline = task.repeatInterval.nextDeadline(task.deadline);
      if (nextDeadline != null) {
        final newTask = task.copyWith(
          id: const Uuid().v4(),
          deadline: nextDeadline,
          status: TaskStatus.active,
          completedAt: null,
          createdAt: DateTime.now().toUtc(),
          updatedAt: DateTime.now().toUtc(),
          // attachmentPaths: [], // Biasanya lampiran tidak diikutkan ke tugas berikutnya
        );

        await _repository.addTask(newTask);

        // Schedule notifications for the new task
        try {
          await _notificationService.scheduleTaskNotifications(newTask);
        } catch (e) {
          AppLogger.error('⚠️ Gagal schedule notif untuk repeat task', e);
        }

        AppLogger.info(
            '🔁 Repeat task dibuat: ${newTask.id} (Interval: ${task.repeatInterval.name})');
      }
    }

    // Batalkan semua notifikasi pending untuk task lama (sudah dilakukan di atas sebelum update? Oh wait, logic lama ada di bawah)
    try {
      await _notificationService.cancelTaskNotifications(task.id);
    } catch (e) {
      AppLogger.error('⚠️ Gagal cancel notifikasi', e);
    }

    AppLogger.info('✅ Task selesai: ${task.id}');
    return completed;
  }
}

/// Use Case: Hapus tugas permanen.
class DeleteTaskUseCase {
  final TaskRepository _repository;
  final NotificationService _notificationService;

  DeleteTaskUseCase({
    required TaskRepository repository,
    required NotificationService notificationService,
  })  : _repository = repository,
        _notificationService = notificationService;

  Future<void> execute(String taskId) async {
    // Cancel notifikasi sebelum hapus
    try {
      await _notificationService.cancelTaskNotifications(taskId);
    } catch (e) {
      AppLogger.error('⚠️ Gagal cancel notifikasi sebelum hapus', e);
    }

    await _repository.deleteTask(taskId);
    AppLogger.info('✅ Task dihapus: $taskId');
  }
}

/// Use Case: Ambil semua tugas.
class GetTasksUseCase {
  final TaskRepository _repository;

  GetTasksUseCase({required TaskRepository repository})
      : _repository = repository;

  Future<List<Task>> execute() => _repository.getAllTasks();
}
