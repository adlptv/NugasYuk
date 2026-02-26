import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../domain/entities/schedule.dart';
import '../../notifiers/schedule_notifier.dart';

class SchedulePage extends ConsumerStatefulWidget {
  const SchedulePage({super.key});

  @override
  ConsumerState<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends ConsumerState<SchedulePage> {
  @override
  Widget build(BuildContext context) {
    final scheduleState = ref.watch(scheduleNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Kuliah'),
        actions: [
          IconButton(
            onPressed: () => _addSchedule(context),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: scheduleState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : scheduleState.errorMessage != null
              ? Center(child: Text('Error: ${scheduleState.errorMessage}'))
              : _buildScheduleList(context, scheduleState.schedules),
    );
  }

  Widget _buildScheduleList(BuildContext context, List<Schedule> list) {
    if (list.isEmpty) {
      return const Center(
        child: Text('Belum ada jadwal kuliah.\nKlik + untuk menambah.'),
      );
    }

    // Kelompokkan per hari
    final grouped = <int, List<Schedule>>{};
    for (final s in list) {
      grouped.putIfAbsent(s.dayOfWeek, () => []).add(s);
    }

    final sortedDays = grouped.keys.toList()..sort();

    return ListView.builder(
      itemCount: sortedDays.length,
      itemBuilder: (context, index) {
        final day = sortedDays[index];
        final daySchedules = grouped[day]!
          ..sort((a, b) => a.startHour.compareTo(b.startHour));

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                daySchedules.first.dayName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ),
            ...daySchedules.map((s) => ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: Text(s.courseName),
                  subtitle: Text(s.timeRange),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await ref
                          .read(scheduleNotifierProvider.notifier)
                          .deleteSchedule(s.id);
                    },
                  ),
                )),
          ],
        );
      },
    );
  }

  Future<void> _addSchedule(BuildContext context) async {
    final titleController = TextEditingController();
    int selectedDay = 1;
    TimeOfDay startTime = const TimeOfDay(hour: 8, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 10, minute: 0);

    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Jadwal'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration:
                      const InputDecoration(labelText: 'Nama Mata Kuliah'),
                ),
                DropdownButtonFormField<int>(
                  value: selectedDay,
                  items: [
                    for (int i = 1; i <= 7; i++)
                      DropdownMenuItem(value: i, child: Text(_getDayName(i))),
                  ],
                  onChanged: (v) => setDialogState(() => selectedDay = v!),
                  decoration: const InputDecoration(labelText: 'Hari'),
                ),
                ListTile(
                  title: const Text('Jam Mulai'),
                  subtitle: Text(startTime.format(ctx)),
                  onTap: () async {
                    final t = await showTimePicker(
                        context: ctx, initialTime: startTime);
                    if (t != null) setDialogState(() => startTime = t);
                  },
                ),
                ListTile(
                  title: const Text('Jam Selesai'),
                  subtitle: Text(endTime.format(ctx)),
                  onTap: () async {
                    final t = await showTimePicker(
                        context: ctx, initialTime: endTime);
                    if (t != null) setDialogState(() => endTime = t);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (added == true && titleController.text.isNotEmpty) {
      final schedule = Schedule(
        id: const Uuid().v4(),
        courseName: titleController.text,
        dayOfWeek: selectedDay,
        startHour: startTime.hour,
        startMinute: startTime.minute,
        endHour: endTime.hour,
        endMinute: endTime.minute,
      );
      await ref.read(scheduleNotifierProvider.notifier).addSchedule(schedule);
    }
  }

  String _getDayName(int day) {
    switch (day) {
      case 1:
        return 'Senin';
      case 2:
        return 'Selasa';
      case 3:
        return 'Rabu';
      case 4:
        return 'Kamis';
      case 5:
        return 'Jumat';
      case 6:
        return 'Sabtu';
      case 7:
        return 'Minggu';
      default:
        return '';
    }
  }
}
