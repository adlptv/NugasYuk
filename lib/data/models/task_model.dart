import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/task.dart';
import '../../domain/entities/app_settings.dart';

// =====================================================================
// HIVE TYPE IDs (konstanta global agar konsisten)
// =====================================================================
// 0 = TaskModel
// 1 = Priority (enum adapter)
// 2 = TaskStatus (enum adapter)
// 3 = SettingsModel
// =====================================================================

// =====================================================================
// TaskModel — Hive model untuk Task entity
// (adapter ditulis manual di task_model_adapters.dart)
// =====================================================================

class TaskModel extends HiveObject {
  TaskModel();

  late String id;
  late String title;
  String? courseName;
  late DateTime deadline; // Disimpan sebagai UTC
  late Priority priority;
  String? notes;
  late TaskStatus status;
  late DateTime createdAt; // UTC
  late DateTime updatedAt; // UTC
  DateTime? completedAt; // UTC — null jika belum selesai
  late RepeatInterval repeatInterval;
  late List<String> tags;
  late bool isGroupTask;
  late int estimatedDuration;
  late int progress;
  late List<String> attachmentPaths;

  /// Konversi dari Domain Entity ke Hive Model
  factory TaskModel.fromEntity(Task task) {
    return TaskModel()
      ..id = task.id
      ..title = task.title
      ..courseName = task.courseName
      ..deadline = task.deadline.toUtc()
      ..priority = task.priority
      ..notes = task.notes
      ..status = task.status
      ..createdAt = task.createdAt.toUtc()
      ..updatedAt = task.updatedAt.toUtc()
      ..completedAt = task.completedAt?.toUtc()
      ..repeatInterval = task.repeatInterval
      ..tags = List.from(task.tags)
      ..isGroupTask = task.isGroupTask
      ..estimatedDuration = task.estimatedDuration
      ..progress = task.progress
      ..attachmentPaths = List.from(task.attachmentPaths);
  }

  /// Konversi dari Hive Model ke Domain Entity
  Task toEntity() {
    return Task(
      id: id,
      title: title,
      courseName: courseName,
      deadline: deadline,
      priority: priority,
      notes: notes,
      attachmentPaths: List.from(attachmentPaths),
      status: status,
      completedAt: completedAt,
      repeatInterval: repeatInterval,
      tags: List.from(tags),
      isGroupTask: isGroupTask,
      estimatedDuration: estimatedDuration,
      progress: progress,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

// =====================================================================
// SettingsModel — Hive model untuk AppSettings
// =====================================================================

class SettingsModel extends HiveObject {
  SettingsModel();

  late bool notifyH3;
  late bool notifyH1;
  late bool notifyH0;
  late bool notifyOverdue;
  late int notifyHour;
  late int notifyMinute;
  late int themeMode; // 0=system, 1=light, 2=dark (ThemeMode.index)
  late bool isOnboardingDone;
  late List<String> favoriteCourses;
  late bool smartReminderEnabled;

  factory SettingsModel.fromEntity(AppSettings s) {
    return SettingsModel()
      ..notifyH3 = s.notifyH3
      ..notifyH1 = s.notifyH1
      ..notifyH0 = s.notifyH0
      ..notifyOverdue = s.notifyOverdue
      ..notifyHour = s.notifyHour
      ..notifyMinute = s.notifyMinute
      ..themeMode = s.themeMode.index
      ..isOnboardingDone = s.isOnboardingDone
      ..favoriteCourses = List.from(s.favoriteCourses)
      ..smartReminderEnabled = s.smartReminderEnabled;
  }

  AppSettings toEntity() {
    return AppSettings(
      notifyH3: notifyH3,
      notifyH1: notifyH1,
      notifyH0: notifyH0,
      notifyOverdue: notifyOverdue,
      notifyHour: notifyHour,
      notifyMinute: notifyMinute,
      themeMode: ThemeMode.values[themeMode],
      isOnboardingDone: isOnboardingDone,
      favoriteCourses: List.from(favoriteCourses),
      smartReminderEnabled: smartReminderEnabled,
    );
  }
}
