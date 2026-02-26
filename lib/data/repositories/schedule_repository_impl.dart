import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/entities/schedule.dart';
import '../../domain/repositories/schedule_repository.dart';
import '../models/schedule_model.dart';

class ScheduleRepositoryImpl implements ScheduleRepository {
  static const String _boxName = 'schedules';

  Box<ScheduleModel> get _box => Hive.box<ScheduleModel>(_boxName);

  @override
  Future<List<Schedule>> getAllSchedules() async {
    return _box.values.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> addSchedule(Schedule schedule) async {
    await _box.put(schedule.id, ScheduleModel.fromEntity(schedule));
  }

  @override
  Future<void> deleteSchedule(String id) async {
    await _box.delete(id);
  }

  @override
  Future<List<Schedule>> getSchedulesByDay(int dayOfWeek) async {
    return _box.values
        .where((m) => m.dayOfWeek == dayOfWeek)
        .map((m) => m.toEntity())
        .toList();
  }
}
