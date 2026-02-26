import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../presentation/pages/onboarding/onboarding_page.dart';
import '../presentation/pages/home/home_page.dart';
import '../presentation/pages/add_edit_task/add_edit_task_page.dart';
import '../presentation/pages/task_detail/task_detail_page.dart';
import '../presentation/pages/calendar/calendar_page.dart';
import '../presentation/pages/stats/stats_page.dart';
import '../presentation/pages/settings/settings_page.dart';
import '../presentation/pages/schedule/schedule_page.dart';
import '../presentation/providers/settings_providers.dart';
import '../domain/entities/task.dart';

// =====================================================================
// ROUTE NAMES — pakai konstanta untuk hindari typo
// =====================================================================
abstract class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String home = '/';
  static const String addTask = '/task/add';
  static const String editTask = '/task/edit';
  static const String taskDetail = '/task/:id';
  static const String calendar = '/calendar';
  static const String stats = '/stats';
  static const String settings = '/settings';
  static const String schedule = '/schedule';
}

// =====================================================================
// ROUTER PROVIDER
// =====================================================================

/// Provider untuk GoRouter — perlu akses Riverpod untuk redirect logic
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,

    // --- Redirect untuk onboarding ---
    redirect: (context, state) async {
      final settingsAsync = ref.read(appSettingsProvider);
      final settings = settingsAsync.valueOrNull;

      // Jika settings belum load, tidak redirect dulu
      if (settings == null) return null;

      final isOnboarding = state.matchedLocation == AppRoutes.onboarding;
      if (!settings.isOnboardingDone && !isOnboarding) {
        return AppRoutes.onboarding;
      }
      if (settings.isOnboardingDone && isOnboarding) {
        return AppRoutes.home;
      }
      return null;
    },

    routes: [
      // Onboarding
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),

      // Shell route untuk bottom navigation bar
      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            name: 'home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: AppRoutes.calendar,
            name: 'calendar',
            builder: (context, state) => const CalendarPage(),
          ),
          GoRoute(
            path: AppRoutes.stats,
            name: 'stats',
            builder: (context, state) => const StatsPage(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            name: 'settings',
            builder: (context, state) => const SettingsPage(),
          ),
          GoRoute(
            path: AppRoutes.schedule,
            name: 'schedule',
            builder: (context, state) => const SchedulePage(),
          ),
        ],
      ),

      // Add Task (modal route, bukan di shell)
      GoRoute(
        path: AppRoutes.addTask,
        name: 'addTask',
        builder: (context, state) => const AddEditTaskPage(),
      ),

      // Edit Task (kirim task object via extra)
      GoRoute(
        path: AppRoutes.editTask,
        name: 'editTask',
        builder: (context, state) {
          final task = state.extra as Task?;
          return AddEditTaskPage(taskToEdit: task);
        },
      ),

      // Task Detail
      GoRoute(
        path: AppRoutes.taskDetail,
        name: 'taskDetail',
        builder: (context, state) {
          final taskId = state.pathParameters['id']!;
          final task = state.extra as Task?;
          return TaskDetailPage(taskId: taskId, initialTask: task);
        },
      ),
    ],

    // Error page jika route tidak ditemukan
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Halaman tidak ditemukan: ${state.uri}'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Kembali ke Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

// =====================================================================
// MAIN SHELL — Bottom Navigation Bar
// =====================================================================

class _MainShell extends StatelessWidget {
  final Widget child;

  const _MainShell({required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _getSelectedIndex(location),
        onDestinationSelected: (index) => _onNavTap(context, index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.task_outlined),
            selectedIcon: Icon(Icons.task),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            selectedIcon: Icon(Icons.school),
            label: 'Jadwal',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Kalender',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Statistik',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }

  int _getSelectedIndex(String location) {
    if (location.startsWith(AppRoutes.schedule)) return 1;
    if (location.startsWith(AppRoutes.calendar)) return 2;
    if (location.startsWith(AppRoutes.stats)) return 3;
    if (location.startsWith(AppRoutes.settings)) return 4;
    return 0;
  }

  void _onNavTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(AppRoutes.home);
      case 1:
        context.go(AppRoutes.schedule);
      case 2:
        context.go(AppRoutes.calendar);
      case 3:
        context.go(AppRoutes.stats);
      case 4:
        context.go(AppRoutes.settings);
    }
  }
}
