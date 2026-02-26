import '../entities/schedule.dart';

abstract class ScheduleRepository {
  Future<List<Schedule>> getAllSchedules();
  Future<void> addSchedule(Schedule schedule);
  Future<void> deleteSchedule(String id);
  Future<List<Schedule>> getSchedulesByDay(int dayOfWeek);
}
