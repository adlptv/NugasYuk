import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_settings.dart';
import 'task_providers.dart';

// =====================================================================
// SETTINGS NOTIFIER
// =====================================================================

/// State Notifier untuk AppSettings.
class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final repo = ref.read(settingsRepositoryProvider);
    final settings = await repo.getSettings();

    // Sync settings ke NotificationService
    ref.read(notificationServiceProvider).updateSettings(settings);

    return settings;
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.saveSettings(newSettings);

    // Sync ke NotificationService
    ref.read(notificationServiceProvider).updateSettings(newSettings);

    state = AsyncData(newSettings);
  }

  Future<void> markOnboardingDone() async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.markOnboardingDone();
    final updated = await repo.getSettings();
    state = AsyncData(updated);
  }
}

/// Provider global untuk AppSettings
final appSettingsProvider =
    AsyncNotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
