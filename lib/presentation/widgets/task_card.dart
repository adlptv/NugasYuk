import 'package:flutter/material.dart';

import '../../domain/entities/task.dart';
import '../../core/extensions/datetime_extension.dart';
import '../../core/constants/app_colors.dart';

/// TaskCard — card item untuk satu tugas di daftar.
///
/// Fitur:
/// - Tap → detail
/// - Checkbox → complete
/// - Swipe kiri → hapus
/// - Swipe kanan → selesai
/// - Warna border kiri sesuai prioritas
/// - Countdown badge
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onComplete;
  final VoidCallback onDelete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final localDeadline = task.localDeadline;

    // Warna countdown
    Color countdownColor;
    if (task.isCompleted) {
      countdownColor = AppColors.statusCompleted;
    } else if (task.isOverdue) {
      countdownColor = AppColors.statusOverdue;
    } else if (localDeadline.isWithin1Day) {
      countdownColor = AppColors.countdownDanger;
    } else if (localDeadline.isWithin3Days) {
      countdownColor = AppColors.countdownWarning;
    } else {
      countdownColor = AppColors.countdownSafe;
    }

    return Dismissible(
      key: ValueKey(task.id),
      // Swipe kiri → hapus
      background: _swipeBackground(
        context,
        alignment: Alignment.centerLeft,
        color: colorScheme.errorContainer,
        icon: Icons.delete_outline,
        label: 'Hapus',
      ),
      // Swipe kanan → selesai
      secondaryBackground: _swipeBackground(
        context,
        alignment: Alignment.centerRight,
        color: Colors.green.shade100,
        icon: Icons.check_circle_outline,
        label: 'Selesai',
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Swipe kanan = hapus
          onDelete();
          return true;
        } else {
          // Swipe kiri = selesai
          if (!task.isCompleted) onComplete();
          return false; // Jangan dismiss, cukup trigger action
        }
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // Garis kiri warna prioritas
                Container(width: 4, color: task.priority.color),

                // Konten utama
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        // Checkbox
                        GestureDetector(
                          onTap: task.isCompleted ? null : onComplete,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: task.isCompleted
                                    ? AppColors.statusCompleted
                                    : task.priority.color,
                                width: 2,
                              ),
                              color: task.isCompleted
                                  ? AppColors.statusCompleted
                                  : Colors.transparent,
                            ),
                            child: task.isCompleted
                                ? const Icon(
                                    Icons.check,
                                    size: 14,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Judul + mata kuliah
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task.title,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: task.isCompleted
                                      ? colorScheme.onSurfaceVariant
                                      : colorScheme.onSurface,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (task.courseName != null) ...[
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: AppColors.getCourseColor(
                                          task.courseName,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      task.courseName!,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 4),
                              // Deadline info + photo indicator
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule,
                                    size: 12,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    localDeadline.shortDate,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  if (task.isGroupTask) ...[
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.groups_outlined,
                                      size: 14,
                                      color: colorScheme.secondary,
                                    ),
                                  ],
                                  if (task.hasAttachments) ...[
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.photo_camera_outlined,
                                      size: 12,
                                      color: colorScheme.primary
                                          .withValues(alpha: 0.7),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      '${task.attachmentCount}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.primary
                                            .withValues(alpha: 0.7),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (task.tags.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 4,
                                  runSpacing: 4,
                                  children: task.tags
                                      .map((tag) => Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: colorScheme
                                                  .secondaryContainer
                                                  .withValues(alpha: 0.5),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              '#$tag',
                                              style:
                                                  textTheme.bodySmall?.copyWith(
                                                fontSize: 10,
                                                color: colorScheme
                                                    .onSecondaryContainer,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ))
                                      .toList(),
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Countdown badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: countdownColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: countdownColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            task.isCompleted
                                ? '✓ Selesai'
                                : localDeadline.countdownText,
                            style: TextStyle(
                              color: countdownColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _swipeBackground(
    BuildContext context, {
    required Alignment alignment,
    required Color color,
    required IconData icon,
    required String label,
  }) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
