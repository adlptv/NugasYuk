import 'package:flutter/material.dart';
import '../../presentation/notifiers/task_list_notifier.dart';

/// EmptyStateWidget — tampil ketika tidak ada tugas di filter tertentu.
class EmptyStateWidget extends StatelessWidget {
  final TaskFilter filter;

  const EmptyStateWidget({super.key, required this.filter});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final data = _getData(filter);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Ilustrasi emoji
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(data.emoji, style: const TextStyle(fontSize: 56)),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              data.title,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              data.subtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  _EmptyStateData _getData(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return const _EmptyStateData(
          emoji: '🎉',
          title: 'Belum ada tugas',
          subtitle: 'Yuk tambah tugas pertamamu!\nTekan tombol + di bawah.',
        );
      case TaskFilter.active:
        return const _EmptyStateData(
          emoji: '💪',
          title: 'Semua tugas sudah beres!',
          subtitle: 'Kerjamu keren banget.\nIstirahatlah sebentar!',
        );
      case TaskFilter.completed:
        return const _EmptyStateData(
          emoji: '📝',
          title: 'Belum ada yang selesai',
          subtitle: 'Selesaikan tugasmu dan\nlistnya akan muncul di sini.',
        );
      case TaskFilter.overdue:
        return const _EmptyStateData(
          emoji: '🌟',
          title: 'Tidak ada yang overdue!',
          subtitle: 'Pertahankan ya!\nDeadlinemu semua on track.',
        );
    }
  }
}

class _EmptyStateData {
  final String emoji;
  final String title;
  final String subtitle;

  const _EmptyStateData({
    required this.emoji,
    required this.title,
    required this.subtitle,
  });
}
