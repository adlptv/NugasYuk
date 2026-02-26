import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';

import '../../../domain/entities/task.dart';
import '../../notifiers/task_list_notifier.dart';
import '../../providers/task_providers.dart';
import '../../../core/extensions/datetime_extension.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_colors.dart';
import '../../../routing/app_router.dart';
import '../../widgets/attachment_section.dart';

/// TaskDetailPage — tampilkan detail lengkap satu tugas.
class TaskDetailPage extends ConsumerStatefulWidget {
  final String taskId;
  final Task? initialTask; // Passed via GoRouter extra untuk tampilan cepat

  const TaskDetailPage({super.key, required this.taskId, this.initialTask});

  @override
  ConsumerState<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends ConsumerState<TaskDetailPage> {
  Task? _task;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _task = widget.initialTask;
    if (_task == null) {
      _loadTask();
    }
  }

  Future<void> _loadTask() async {
    setState(() => _isLoading = true);
    final repo = ref.read(taskRepositoryProvider);
    final task = await repo.getTaskById(widget.taskId);
    if (mounted) {
      setState(() {
        _task = task;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final task = _task;
    if (task == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Tugas tidak ditemukan')),
      );
    }

    // Tentukan warna status
    Color statusColor;
    if (task.isCompleted) {
      statusColor = AppColors.statusCompleted;
    } else if (task.isOverdue) {
      statusColor = AppColors.statusOverdue;
    } else {
      statusColor = AppColors.statusActive;
    }

    final localDeadline = task.localDeadline;
    final countdown = localDeadline.countdownText;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        actions: [
          // Tombol Edit
          if (!task.isCompleted)
            IconButton(
              onPressed: () async {
                await context.push(AppRoutes.editTask, extra: task);
                _loadTask(); // Refresh setelah edit
              },
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit',
            ),
          // Tombol hapus
          IconButton(
            onPressed: () => _confirmDelete(context),
            icon: Icon(Icons.delete_outline, color: colorScheme.error),
            tooltip: 'Hapus',
          ),
          // Tombol Share
          IconButton(
            onPressed: () => _shareTask(task),
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Bagikan ke Kelompok',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header Card ---
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Prioritas + Mata Kuliah
                    Row(
                      children: [
                        _PriorityBadge(priority: task.priority),
                        if (task.courseName != null) ...[
                          const SizedBox(width: 8),
                          Chip(
                            label: Text(task.courseName!),
                            avatar: const Icon(Icons.school_outlined, size: 16),
                            visualDensity: VisualDensity.compact,
                          ),
                        ],
                        const Spacer(),
                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: statusColor),
                          ),
                          child: Text(
                            task.isCompleted
                                ? '✓ Selesai'
                                : task.isOverdue
                                    ? 'Overdue!'
                                    : 'Aktif',
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Judul
                    Text(
                      task.title,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // --- Deadline Card ---
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.schedule,
                          color: colorScheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Deadline',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat(
                        "EEEE, d MMMM yyyy 'pukul' HH:mm",
                        'id_ID',
                      ).format(localDeadline),
                      style: textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      task.isCompleted ? AppStrings.countdownDone : countdown,
                      style: textTheme.titleMedium?.copyWith(
                        color: task.isCompleted
                            ? AppColors.statusCompleted
                            : task.isOverdue
                                ? AppColors.statusOverdue
                                : localDeadline.isWithin1Day
                                    ? AppColors.countdownDanger
                                    : localDeadline.isWithin3Days
                                        ? AppColors.countdownWarning
                                        : AppColors.countdownSafe,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- Catatan Card (jika ada) ---
            if (task.notes != null && task.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notes,
                            color: colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Catatan',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(task.notes!, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ],

            // --- Foto Lampiran 📸 (jika ada) ---
            if (task.hasAttachments) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: AttachmentSection(
                    attachmentPaths: task.attachmentPaths,
                    editable: false,
                    taskTitle: task.title,
                  ),
                ),
              ),
            ],

            const SizedBox(height: 12),

            // --- Info dibuat/diupdate ---
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _InfoRow(
                      icon: Icons.add_circle_outline,
                      label: 'Dibuat',
                      value: task.createdAt.toLocal().deadlineDisplay,
                    ),
                    const Divider(height: 16),
                    _InfoRow(
                      icon: Icons.update,
                      label: 'Diperbarui',
                      value: task.updatedAt.toLocal().deadlineDisplay,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // --- Action Buttons ---
            if (!task.isCompleted)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _completeTask(context, task),
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text(AppStrings.buttonComplete),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.statusCompleted,
                  ),
                ),
              ),

            if (!task.isCompleted) const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmDelete(context),
                icon: Icon(Icons.delete_outline, color: colorScheme.error),
                label: Text(
                  'Hapus Tugas',
                  style: TextStyle(color: colorScheme.error),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: colorScheme.error),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Future<void> _completeTask(BuildContext context, Task task) async {
    await ref.read(taskListProvider.notifier).completeTask(task);
    if (mounted) {
      setState(() => _task = task.copyWith(status: TaskStatus.completed));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas berhasil diselesaikan! 🎉'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.dialogDeleteTitle),
        content: const Text(AppStrings.dialogDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.buttonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text(AppStrings.dialogDeleteConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await ref.read(taskListProvider.notifier).deleteTask(widget.taskId);
      if (mounted) context.pop();
    }
  }

  void _shareTask(Task task) {
    // Buat JSON sederhana untuk sharing
    final map = {
      'type': 'TugasPintar_GroupTask',
      'title': task.title,
      'course': task.courseName,
      'deadline': task.deadline.toIso8601String(),
      'priority': task.priority.index,
      'notes': task.notes,
      'tags': task.tags,
    };
    final jsonStr = jsonEncode(map);
    Share.share(
      'Sstt! Ada tugas kelompok baru di TugasPintar:\n\n'
      'Title: ${task.title}\n'
      'Deadline: ${task.localDeadline.shortDate}\n\n'
      'Buka TugasPintar > Klik Tambah > Tempel Kode ini:\n'
      '$jsonStr',
      subject: 'Tugas Kelompok: ${task.title}',
    );
  }
}

// =====================================================================
// HELPER WIDGETS
// =====================================================================

class _PriorityBadge extends StatelessWidget {
  final Priority priority;
  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: priority.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: priority.color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag, size: 14, color: priority.color),
          const SizedBox(width: 4),
          Text(
            priority.label,
            style: TextStyle(
              color: priority.color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodySmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
