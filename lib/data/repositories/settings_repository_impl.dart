import 'package:hive_flutter/hive_flutter.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../models/task_model.dart';
import '../../core/utils/logger.dart';

/// Implementasi SettingsRepository menggunakan Hive (box 'settings').
class SettingsRepositoryImpl implements SettingsRepository {
  static const String _boxName = 'settings';
  static const String _key = 'app_settings';

  Box get _box => Hive.box(_boxName);

  @override
  Future<AppSettings> getSettings() async {
    try {
      final raw = _box.get(_key);
      if (raw == null) return AppSettings.defaults;
      if (raw is SettingsModel) return raw.toEntity();
      return AppSettings.defaults;
    } catch (e, st) {
      AppLogger.error('❌ Gagal getSettings', e, st);
      return AppSettings.defaults;
    }
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    try {
      final model = SettingsModel.fromEntity(settings);
      await _box.put(_key, model);
    } catch (e, st) {
      AppLogger.error('❌ Gagal saveSettings', e, st);
      rethrow;
    }
  }

  @override
  Future<void> markOnboardingDone() async {
    final current = await getSettings();
    await saveSettings(current.copyWith(isOnboardingDone: true));
  }
}
