import '../entities/app_settings.dart';

/// Interface untuk settings repository.
abstract class SettingsRepository {
  Future<AppSettings> getSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<void> markOnboardingDone();
}
