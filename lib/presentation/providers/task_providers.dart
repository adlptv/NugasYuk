import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/task_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/repositories/task_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/usecases/task/add_task_usecase.dart';
import '../../domain/usecases/task/update_task_usecase.dart';
import '../../domain/usecases/task/task_usecases.dart';
import '../../services/notification_service.dart';
import '../../services/smart_reminder_service.dart';
import '../../services/streak_service.dart';
import '../../services/conflict_service.dart';
import '../../services/backup_service.dart';
import '../../services/prioritization_service.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../../data/repositories/schedule_repository_impl.dart';

// =====================================================================
// INFRASTRUCTURE PROVIDERS
// =====================================================================

/// Provider untuk NotificationService singleton
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

/// Provider untuk TaskRepository (Hive implementation)
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl();
});

/// Provider untuk SettingsRepository (Hive implementation)
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepositoryImpl();
});

/// Provider untuk SmartReminderService
final smartReminderServiceProvider = Provider<SmartReminderService>((ref) {
  return SmartReminderService(ref.watch(taskRepositoryProvider));
});

/// Provider untuk StreakService
final streakServiceProvider = Provider<StreakService>((ref) {
  return StreakService(ref.watch(taskRepositoryProvider));
});

/// Provider untuk ScheduleRepository
final scheduleRepositoryProvider = Provider<ScheduleRepository>((ref) {
  return ScheduleRepositoryImpl();
});

/// Provider untuk ConflictService
final conflictServiceProvider = Provider<ConflictService>((ref) {
  return ConflictService(
    ref.watch(taskRepositoryProvider),
    ref.watch(scheduleRepositoryProvider),
  );
});

/// Provider untuk BackupService
final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(ref.watch(taskRepositoryProvider));
});

/// Provider untuk PrioritizationService (AI)
final prioritizationServiceProvider = Provider<PrioritizationService>((ref) {
  return PrioritizationService();
});

// =====================================================================
// USE CASE PROVIDERS
// =====================================================================

final addTaskUseCaseProvider = Provider<AddTaskUseCase>((ref) {
  return AddTaskUseCase(
    repository: ref.watch(taskRepositoryProvider),
    notificationService: ref.watch(notificationServiceProvider),
  );
});

final updateTaskUseCaseProvider = Provider<UpdateTaskUseCase>((ref) {
  return UpdateTaskUseCase(
    repository: ref.watch(taskRepositoryProvider),
    notificationService: ref.watch(notificationServiceProvider),
  );
});

final completeTaskUseCaseProvider = Provider<CompleteTaskUseCase>((ref) {
  return CompleteTaskUseCase(
    repository: ref.watch(taskRepositoryProvider),
    notificationService: ref.watch(notificationServiceProvider),
  );
});

final deleteTaskUseCaseProvider = Provider<DeleteTaskUseCase>((ref) {
  return DeleteTaskUseCase(
    repository: ref.watch(taskRepositoryProvider),
    notificationService: ref.watch(notificationServiceProvider),
  );
});

final getTasksUseCaseProvider = Provider<GetTasksUseCase>((ref) {
  return GetTasksUseCase(repository: ref.watch(taskRepositoryProvider));
});
