import 'package:flutter/material.dart';
import '../../presentation/notifiers/task_list_notifier.dart';

/// FilterChipBar — baris chip filter tugas di HomePage dengan kolom pencarian.
class FilterChipBar extends StatelessWidget {
  final TaskFilter selectedFilter;
  final ValueChanged<TaskFilter> onFilterChanged;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;

  const FilterChipBar({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.searchQuery,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Search field 🔍
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Cari tugas, matkul, atau tag...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        onSearchChanged('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest
                  .withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: TaskFilter.values
                .map(
                  (filter) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(_label(filter)),
                      selected: filter == selectedFilter,
                      onSelected: (_) => onFilterChanged(filter),
                      avatar: Icon(_icon(filter), size: 16),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  String _label(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return 'Semua';
      case TaskFilter.active:
        return 'Aktif';
      case TaskFilter.completed:
        return 'Selesai';
      case TaskFilter.overdue:
        return 'Overdue';
    }
  }

  IconData _icon(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.all:
        return Icons.list;
      case TaskFilter.active:
        return Icons.pending_outlined;
      case TaskFilter.completed:
        return Icons.check_circle_outline;
      case TaskFilter.overdue:
        return Icons.warning_amber_outlined;
    }
  }
}
