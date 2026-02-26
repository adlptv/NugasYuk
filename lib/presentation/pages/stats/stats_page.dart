import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../notifiers/task_list_notifier.dart';
import '../../../domain/entities/task.dart';
import '../../../core/constants/app_colors.dart';

/// StatsPage — statistik tugas sederhana.
class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskState = ref.watch(taskListProvider);
    final tasks = taskState.tasks;

    // Hitung statistik
    final stats = _computeStats(tasks);

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik 📊')),
      body: tasks.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.bar_chart, size: 64, color: Colors.grey),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada data statistik.\nTambah tugas untuk mulai tracking!',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // --- Ringkasan ---
                _SectionTitle(title: 'Ringkasan Semua Waktu'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        value: '${stats.total}',
                        label: 'Total Tugas',
                        icon: Icons.task_alt,
                        color: AppColors.statusActive,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        value: '${stats.completed}',
                        label: 'Selesai',
                        icon: Icons.check_circle,
                        color: AppColors.statusCompleted,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        value: '${stats.overdue}',
                        label: 'Overdue',
                        icon: Icons.warning,
                        color: AppColors.statusOverdue,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // --- Completion Rate ---
                _SectionTitle(title: 'Task Completion Rate'),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Tugas Diselesaikan'),
                            Text(
                              '${stats.completionRatePercent}%',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: stats.completionRatePercent >= 70
                                    ? AppColors.statusCompleted
                                    : AppColors.countdownWarning,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: stats.completionRate,
                          backgroundColor: Colors.grey.withValues(alpha: 0.2),
                          valueColor: AlwaysStoppedAnimation(
                            stats.completionRatePercent >= 70
                                ? AppColors.statusCompleted
                                : AppColors.countdownWarning,
                          ),
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${stats.completed} dari ${stats.total} tugas selesai',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // --- Mata Kuliah Tersibuk ---
                if (stats.courseCounts.isNotEmpty) ...[
                  _SectionTitle(title: 'Mata Kuliah Tersibuk'),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: stats.courseCounts.entries
                            .take(5)
                            .map(
                              (e) => _CourseBar(
                                name: e.key,
                                count: e.value,
                                maxCount: stats.courseCounts.values.reduce(
                                  (a, b) => a > b ? a : b,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 32),
              ],
            ),
    );
  }

  _StatsData _computeStats(List<Task> tasks) {
    final total = tasks.length;
    final completed = tasks.where((t) => t.isCompleted).length;
    final overdue = tasks.where((t) => t.isOverdue).length;
    final completionRate = total > 0 ? completed / total : 0.0;

    // Hitung per mata kuliah
    final courseCounts = <String, int>{};
    for (final task in tasks) {
      final course = task.courseName ?? 'Lainnya';
      courseCounts[course] = (courseCounts[course] ?? 0) + 1;
    }

    // Sort berdasarkan banyak tugas
    final sorted = Map.fromEntries(
      courseCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );

    return _StatsData(
      total: total,
      completed: completed,
      overdue: overdue,
      completionRate: completionRate,
      courseCounts: sorted,
    );
  }
}

class _StatsData {
  final int total;
  final int completed;
  final int overdue;
  final double completionRate;
  final Map<String, int> courseCounts;

  _StatsData({
    required this.total,
    required this.completed,
    required this.overdue,
    required this.completionRate,
    required this.courseCounts,
  });

  int get completionRatePercent => (completionRate * 100).round();
}

// =====================================================================
// HELPER WIDGETS
// =====================================================================

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 28,
              ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseBar extends StatelessWidget {
  final String name;
  final int count;
  final int maxCount;

  const _CourseBar({
    required this.name,
    required this.count,
    required this.maxCount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Text('$count tugas'),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: maxCount > 0 ? count / maxCount : 0,
            borderRadius: BorderRadius.circular(4),
            minHeight: 6,
          ),
        ],
      ),
    );
  }
}
