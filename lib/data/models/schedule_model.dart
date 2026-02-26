import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/schedule.dart';

class ScheduleModel extends HiveObject {
  ScheduleModel();

  @HiveField(0)
  late String id;

  @HiveField(1)
  late String courseName;

  @HiveField(2)
  late int dayOfWeek;

  @HiveField(3)
  late int startHour;

  @HiveField(4)
  late int startMinute;

  @HiveField(5)
  late int endHour;

  @HiveField(6)
  late int endMinute;

  @HiveField(7)
  int? colorHex;

  factory ScheduleModel.fromEntity(Schedule entity) {
    return ScheduleModel()
      ..id = entity.id
      ..courseName = entity.courseName
      ..dayOfWeek = entity.dayOfWeek
      ..startHour = entity.startHour
      ..startMinute = entity.startMinute
      ..endHour = entity.endHour
      ..endMinute = entity.endMinute
      ..colorHex = entity.colorHex;
  }

  Schedule toEntity() {
    return Schedule(
      id: id,
      courseName: courseName,
      dayOfWeek: dayOfWeek,
      startHour: startHour,
      startMinute: startMinute,
      endHour: endHour,
      endMinute: endMinute,
      colorHex: colorHex,
    );
  }
}

class ScheduleModelAdapter extends TypeAdapter<ScheduleModel> {
  @override
  final int typeId = 5;

  @override
  ScheduleModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ScheduleModel()
      ..id = fields[0] as String
      ..courseName = fields[1] as String
      ..dayOfWeek = fields[2] as int
      ..startHour = fields[3] as int
      ..startMinute = fields[4] as int
      ..endHour = fields[5] as int
      ..endMinute = fields[6] as int
      ..colorHex = fields[7] as int?;
  }

  @override
  void write(BinaryWriter writer, ScheduleModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.courseName)
      ..writeByte(2)
      ..write(obj.dayOfWeek)
      ..writeByte(3)
      ..write(obj.startHour)
      ..writeByte(4)
      ..write(obj.startMinute)
      ..writeByte(5)
      ..write(obj.endHour)
      ..writeByte(6)
      ..write(obj.endMinute)
      ..writeByte(7)
      ..write(obj.colorHex);
  }
}
