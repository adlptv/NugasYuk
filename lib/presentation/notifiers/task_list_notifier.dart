import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task.dart';
import '../providers/task_providers.dart';

// =====================================================================
// TASK FILTER ENUM
// =====================================================================

enum TaskFilter { all, active, completed, overdue }

// =====================================================================
// TASK LIST NOTIFIER
// =====================================================================

/// State yang dikelola TaskListNotifier
class TaskListState {
  final List<Task> tasks;
  final TaskFilter filter;
  final bool isLoading;
  final String? errorMessage;
  final String searchQuery; // Untuk filter mata kuliah / tag

  const TaskListState({
    this.tasks = const [],
    this.filter = TaskFilter.all,
    this.isLoading = false,
    this.errorMessage,
    this.searchQuery = '',
  });

  TaskListState copyWith({
    List<Task>? tasks,
    TaskFilter? filter,
    bool? isLoading,
    String? errorMessage,
    String? searchQuery,
  }) {
    return TaskListState(
      tasks: tasks ?? this.tasks,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  /// Tugas yang terfilter berdasarkan filter aktif
  /// Tugas yang terfilter berdasarkan filter aktif dan search query
  List<Task> get filteredTasks {
    List<Task> result;
    switch (filter) {
      case TaskFilter.all:
        result = tasks;
      case TaskFilter.active:
        result = tasks
            .where((t) => t.status == TaskStatus.active && !t.isOverdue)
            .toList();
      case TaskFilter.completed:
        result = tasks.where((t) => t.isCompleted).toList();
      case TaskFilter.overdue:
        result = tasks.where((t) => t.isOverdue).toList();
    }

    if (searchQuery.isNotEmpty) {
      final q = searchQuery.toLowerCase();
      result = result.where((t) {
        final matchCourse = t.courseName?.toLowerCase().contains(q) ?? false;
        final matchTag = t.tags.any((tag) => tag.toLowerCase().contains(q));
        final matchTitle = t.title.toLowerCase().contains(q);
        return matchCourse || matchTag || matchTitle;
      }).toList();
    }
    return result;
  }

  int get overdueCount => tasks.where((t) => t.isOverdue).length;
}

/// Notifier untuk daftar tugas di HomePage.
class TaskListNotifier extends Notifier<TaskListState> {
  @override
  TaskListState build() {
    // Load tasks saat pertama build
    _loadTasks();
    return const TaskListState(isLoading: true);
  }

  Future<void> _loadTasks() async {
    try {
      final useCase = ref.read(getTasksUseCaseProvider);
      final tasks = await useCase.execute();
      state = state.copyWith(
        tasks: tasks,
        isLoading: false,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Gagal memuat tugas: ${e.toString()}',
      );
    }
  }

  /// Refresh list dari database
  Future<void> refresh() => _loadTasks();

  /// Ganti filter aktif
  void setFilter(TaskFilter filter) {
    state = state.copyWith(filter: filter);
  }

  /// Update search query
  void setSearchQuery(String q) {
    state = state.copyWith(searchQuery: q);
  }

  /// Tambah tugas baru dan refresh list
  Future<void> addTask({
    required String title,
    required DateTime deadline,
    String? courseName,
    Priority priority = Priority.medium,
    String? notes,
    RepeatInterval repeatInterval = RepeatInterval.none,
    List<String> tags = const [],
    bool isGroupTask = false,
    int estimatedDuration = 60,
    int progress = 0,
    List<String> attachmentPaths = const [],
  }) async {
    final useCase = ref.read(addTaskUseCaseProvider);
    await useCase.execute(
      title: title,
      deadline: deadline,
      courseName: courseName,
      priority: priority,
      notes: notes,
      repeatInterval: repeatInterval,
      tags: tags,
      isGroupTask: isGroupTask,
      estimatedDuration: estimatedDuration,
      progress: progress,
      attachmentPaths: attachmentPaths,
    );
    await _loadTasks();
  }

  /// Update tugas yang ada
  Future<void> updateTask({
    required Task original,
    required String title,
    required DateTime deadline,
    String? courseName,
    Priority? priority,
    String? notes,
    RepeatInterval? repeatInterval,
    List<String>? tags,
    bool? isGroupTask,
    int? estimatedDuration,
    int? progress,
    List<String>? attachmentPaths,
  }) async {
    final useCase = ref.read(updateTaskUseCaseProvider);
    await useCase.execute(
      original: original,
      title: title,
      deadline: deadline,
      courseName: courseName,
      priority: priority,
      notes: notes,
      repeatInterval: repeatInterval,
      tags: tags,
      isGroupTask: isGroupTask,
      estimatedDuration: estimatedDuration,
      progress: progress,
      attachmentPaths: attachmentPaths,
    );
    await _loadTasks();
  }

  /// Tandai tugas selesai
  Future<void> completeTask(Task task) async {
    final useCase = ref.read(completeTaskUseCaseProvider);
    await useCase.execute(task);
    await _loadTasks();
  }

  /// Hapus tugas
  Future<void> deleteTask(String taskId) async {
    final useCase = ref.read(deleteTaskUseCaseProvider);
    await useCase.execute(taskId);
    await _loadTasks();
  }
}

/// Global provider untuk TaskList
final taskListProvider = NotifierProvider<TaskListNotifier, TaskListState>(
  TaskListNotifier.new,
);
