import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:go_router/go_router.dart';

import '../../../domain/entities/task.dart';
import '../../notifiers/task_list_notifier.dart';
import '../../../core/constants/app_colors.dart';
import '../../widgets/task_card.dart';

/// CalendarPage — tampilan kalender dengan dot indikator per tanggal.
class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    final taskState = ref.watch(taskListProvider);
    final allTasks = taskState.tasks;

    // Map date → list tasks (untuk event calendar)
    final tasksByDate = <DateTime, List<Task>>{};
    for (final task in allTasks) {
      final day = task.localDeadline;
      final key = DateTime(day.year, day.month, day.day);
      tasksByDate.putIfAbsent(key, () => []).add(task);
    }

    // Tugas di hari terpilih
    final selectedKey = DateTime(
      _selectedDay.year,
      _selectedDay.month,
      _selectedDay.day,
    );
    final selectedTasks = tasksByDate[selectedKey] ?? [];

    return Scaffold(
      appBar: AppBar(title: const Text('Kalender Tugas')),
      body: Column(
        children: [
          // --- Table Calendar ---
          TableCalendar<Task>(
            firstDay: DateTime.now().subtract(const Duration(days: 365)),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
            calendarFormat: _calendarFormat,
            eventLoader: (day) {
              final key = DateTime(day.year, day.month, day.day);
              return tasksByDate[key] ?? [];
            },
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() => _calendarFormat = format);
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            calendarStyle: CalendarStyle(
              // Dot indikator untuk hari yang ada tugas
              markerDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.bold,
              ),
            ),
            headerStyle: const HeaderStyle(
              formatButtonShowsNext: false,
              titleCentered: true,
            ),
            // Custom builder untuk dot berwarna sesuai status
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, day, events) {
                if (events.isEmpty) return null;
                final hasOverdue = events.any((t) => t.isOverdue);
                final allDone = events.every((t) => t.isCompleted);
                final color = hasOverdue
                    ? AppColors.statusOverdue
                    : allDone
                        ? AppColors.statusCompleted
                        : AppColors.statusActive;
                return Positioned(
                  bottom: 4,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(height: 1),

          // --- List tugas di hari terpilih ---
          Expanded(
            child: selectedTasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_available,
                          size: 64,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Hari ini tidak ada deadline.\nNikmati waktu luangmu 😊',
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: selectedTasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final task = selectedTasks[i];
                      return TaskCard(
                        task: task,
                        onTap: () =>
                            context.push('/task/${task.id}', extra: task),
                        onComplete: () => ref
                            .read(taskListProvider.notifier)
                            .completeTask(task),
                        onDelete: () => ref
                            .read(taskListProvider.notifier)
                            .deleteTask(task.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
