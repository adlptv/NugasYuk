import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../services/notification_service.dart';
import '../../notifiers/task_list_notifier.dart';
import '../../../routing/app_router.dart';
import '../../../core/constants/app_strings.dart';
import '../../widgets/task_card.dart';
import '../../widgets/filter_chip_bar.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/notification_banner.dart';
import '../../widgets/quick_add_bottom_sheet.dart';
import '../../widgets/streak_card.dart';
import '../../widgets/conflict_warning_card.dart';
import '../../widgets/ai_recommendation_card.dart';

/// HomePage — layar utama daftar tugas.
///
/// Menampilkan:
/// - Banner notifikasi jika izin belum diberikan
/// - Filter chips (Semua / Aktif / Selesai / Overdue)
/// - List tugas dengan swipe actions
/// - FAB Quick Add (⚡) + tombol form lengkap
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _hasNotifPermission = true;

  @override
  void initState() {
    super.initState();
    _checkNotifPermission();
  }

  Future<void> _checkNotifPermission() async {
    final hasPermission = await NotificationService.instance.hasPermission();
    if (mounted) {
      setState(() => _hasNotifPermission = hasPermission);
    }
  }

  /// Buka Quick Add bottom sheet
  Future<void> _openQuickAdd() async {
    final added = await QuickAddBottomSheet.show(context);
    if (added == true && mounted) {
      // Refresh list setelah tugas ditambahkan
      ref.read(taskListProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskState = ref.watch(taskListProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NugasYuk! 📚'),
        actions: [
          // Badge untuk overdue count
          if (taskState.overdueCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Badge(
                label: Text('${taskState.overdueCount}'),
                child: const Icon(Icons.warning_amber_rounded),
              ),
            ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () => ref.read(taskListProvider.notifier).refresh(),
        child: CustomScrollView(
          slivers: [
            // --- Banner notifikasi jika izin ditolak ---
            if (!_hasNotifPermission)
              SliverToBoxAdapter(
                child: NotificationBannerWidget(
                  onTapEnable: () async {
                    await NotificationService.instance.requestPermission();
                    await _checkNotifPermission();
                  },
                ),
              ),

            // --- Filter chips ---
            SliverToBoxAdapter(
              child: FilterChipBar(
                selectedFilter: taskState.filter,
                onFilterChanged: (filter) {
                  ref.read(taskListProvider.notifier).setFilter(filter);
                },
                searchQuery: taskState.searchQuery,
                onSearchChanged: (q) {
                  ref.read(taskListProvider.notifier).setSearchQuery(q);
                },
              ),
            ),

            // --- Streak & Conflict Warnings & AI ---
            const SliverToBoxAdapter(child: StreakCard()),
            const SliverToBoxAdapter(child: AIRecommendationCard()),
            const SliverToBoxAdapter(child: ConflictWarningCard()),

            // --- Loading state ---
            if (taskState.isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            // --- Error state ---
            else if (taskState.errorMessage != null)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: colorScheme.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        taskState.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colorScheme.error),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.tonal(
                        onPressed: () =>
                            ref.read(taskListProvider.notifier).refresh(),
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              )
            // --- Empty state ---
            else if (taskState.filteredTasks.isEmpty)
              SliverFillRemaining(
                child: EmptyStateWidget(filter: taskState.filter),
              )
            // --- Task list ---
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverList.separated(
                  itemCount: taskState.filteredTasks.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final task = taskState.filteredTasks[index];
                    return TaskCard(
                      task: task,
                      onTap: () =>
                          context.push('/task/${task.id}', extra: task),
                      onComplete: () => ref
                          .read(taskListProvider.notifier)
                          .completeTask(task),
                      onDelete: () => _confirmDelete(context, task.id),
                    );
                  },
                ),
              ),
          ],
        ),
      ),

      // --- FAB: Quick Add (primary) + Form lengkap (secondary) ---
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Tombol kecil: buka form lengkap
          FloatingActionButton.small(
            onPressed: () => context.push(AppRoutes.addTask),
            heroTag: 'fab_full_form',
            backgroundColor: colorScheme.surfaceContainerHighest,
            foregroundColor: colorScheme.onSurface,
            elevation: 2,
            tooltip: 'Form Lengkap',
            child: const Icon(Icons.edit_note_rounded, size: 22),
          ),
          const SizedBox(height: 10),
          // Tombol utama: Quick Add ⚡
          FloatingActionButton.extended(
            onPressed: _openQuickAdd,
            icon: const Icon(Icons.bolt_rounded),
            label: const Text('Quick Add'),
            heroTag: 'fab_quick_add',
            tooltip: 'Tambah tugas cepat',
          ),
        ],
      ),
    );
  }

  /// Dialog konfirmasi hapus tugas
  Future<void> _confirmDelete(BuildContext context, String taskId) async {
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
      ref.read(taskListProvider.notifier).deleteTask(taskId);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Tugas berhasil dihapus')));
    }
  }
}
