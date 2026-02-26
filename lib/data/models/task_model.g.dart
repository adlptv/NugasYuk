// HAND-WRITTEN TypeAdapters untuk TaskModel dan SettingsModel
// (menggantikan code generation dari hive_generator)
//
// TypeId mapping:
//   0 = TaskModelAdapter
//   1 = PriorityAdapter
//   2 = TaskStatusAdapter
//   3 = SettingsModelAdapter
//   4 = RepeatIntervalAdapter

import 'package:hive_flutter/hive_flutter.dart';

import '../../domain/entities/task.dart';
import 'task_model.dart';

// =====================================================================
// TypeAdapter untuk TaskModel
// =====================================================================

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 0;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel()
      ..id = fields[0] as String
      ..title = fields[1] as String
      ..courseName = fields[2] as String?
      ..deadline = fields[3] as DateTime
      ..priority = fields[4] as Priority
      ..notes = fields[5] as String?
      ..status = fields[6] as TaskStatus
      ..createdAt = fields[7] as DateTime
      ..updatedAt = fields[8] as DateTime
      ..tags = (fields[9] as List?)?.cast<String>() ?? []
      ..attachmentPaths = (fields[10] as List?)?.cast<String>() ?? []
      ..completedAt = fields[11] as DateTime?
      ..repeatInterval = fields[12] as RepeatInterval? ?? RepeatInterval.none
      ..isGroupTask = fields[13] as bool? ?? false
      ..estimatedDuration = fields[14] as int? ?? 60
      ..progress = fields[15] as int? ?? 0;
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(16) // jumlah field
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.courseName)
      ..writeByte(3)
      ..write(obj.deadline)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt)
      ..writeByte(9)
      ..write(obj.tags)
      ..writeByte(10)
      ..write(obj.attachmentPaths)
      ..writeByte(11)
      ..write(obj.completedAt)
      ..writeByte(12)
      ..write(obj.repeatInterval)
      ..writeByte(13)
      ..write(obj.isGroupTask)
      ..writeByte(14)
      ..write(obj.estimatedDuration)
      ..writeByte(15)
      ..write(obj.progress);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  @override
  int get hashCode => typeId.hashCode;
}

// =====================================================================
// TypeAdapter untuk enum Priority
// =====================================================================

class PriorityAdapter extends TypeAdapter<Priority> {
  @override
  final int typeId = 1;

  @override
  Priority read(BinaryReader reader) {
    return Priority.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, Priority obj) {
    writer.writeByte(obj.index);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  @override
  int get hashCode => typeId.hashCode;
}

// =====================================================================
// TypeAdapter untuk enum TaskStatus
// =====================================================================

class TaskStatusAdapter extends TypeAdapter<TaskStatus> {
  @override
  final int typeId = 2;

  @override
  TaskStatus read(BinaryReader reader) {
    return TaskStatus.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, TaskStatus obj) {
    writer.writeByte(obj.index);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  @override
  int get hashCode => typeId.hashCode;
}

// =====================================================================
// TypeAdapter untuk enum RepeatInterval
// =====================================================================

class RepeatIntervalAdapter extends TypeAdapter<RepeatInterval> {
  @override
  final int typeId = 4;

  @override
  RepeatInterval read(BinaryReader reader) {
    final index = reader.readByte();
    if (index >= RepeatInterval.values.length) return RepeatInterval.none;
    return RepeatInterval.values[index];
  }

  @override
  void write(BinaryWriter writer, RepeatInterval obj) {
    writer.writeByte(obj.index);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RepeatIntervalAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  @override
  int get hashCode => typeId.hashCode;
}

// =====================================================================
// TypeAdapter untuk SettingsModel
// =====================================================================

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 3;

  @override
  SettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SettingsModel()
      ..notifyH3 = fields[0] as bool? ?? true
      ..notifyH1 = fields[1] as bool? ?? true
      ..notifyH0 = fields[2] as bool? ?? true
      ..notifyOverdue = fields[3] as bool? ?? true
      ..notifyHour = fields[4] as int? ?? 8
      ..notifyMinute = fields[5] as int? ?? 0
      ..themeMode = fields[6] as int? ?? 0
      ..isOnboardingDone = fields[7] as bool? ?? false
      ..favoriteCourses = (fields[8] as List?)?.cast<String>() ?? []
      ..smartReminderEnabled = fields[9] as bool? ?? true;
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer
      ..writeByte(10) // jumlah field
      ..writeByte(0)
      ..write(obj.notifyH3)
      ..writeByte(1)
      ..write(obj.notifyH1)
      ..writeByte(2)
      ..write(obj.notifyH0)
      ..writeByte(3)
      ..write(obj.notifyOverdue)
      ..writeByte(4)
      ..write(obj.notifyHour)
      ..writeByte(5)
      ..write(obj.notifyMinute)
      ..writeByte(6)
      ..write(obj.themeMode)
      ..writeByte(7)
      ..write(obj.isOnboardingDone)
      ..writeByte(8)
      ..write(obj.favoriteCourses)
      ..writeByte(9)
      ..write(obj.smartReminderEnabled);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  @override
  int get hashCode => typeId.hashCode;
}
