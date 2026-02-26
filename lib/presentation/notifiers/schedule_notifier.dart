import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/schedule.dart';
import '../providers/task_providers.dart';

class ScheduleState {
  final List<Schedule> schedules;
  final bool isLoading;
  final String? errorMessage;

  const ScheduleState({
    this.schedules = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ScheduleState copyWith({
    List<Schedule>? schedules,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ScheduleState(
      schedules: schedules ?? this.schedules,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class ScheduleNotifier extends Notifier<ScheduleState> {
  @override
  ScheduleState build() {
    _loadSchedules();
    return const ScheduleState(isLoading: true);
  }

  Future<void> _loadSchedules() async {
    try {
      final repo = ref.read(scheduleRepositoryProvider);
      final list = await repo.getAllSchedules();
      state = state.copyWith(schedules: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> addSchedule(Schedule schedule) async {
    final repo = ref.read(scheduleRepositoryProvider);
    await repo.addSchedule(schedule);
    await _loadSchedules();
  }

  Future<void> deleteSchedule(String id) async {
    final repo = ref.read(scheduleRepositoryProvider);
    await repo.deleteSchedule(id);
    await _loadSchedules();
  }

  Future<void> refresh() => _loadSchedules();
}

final scheduleNotifierProvider =
    NotifierProvider<ScheduleNotifier, ScheduleState>(
  ScheduleNotifier.new,
);
