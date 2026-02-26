import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../routing/app_router.dart';

import '../../providers/settings_providers.dart';
import '../../providers/task_providers.dart';
import '../../../domain/entities/app_settings.dart';
import '../../../core/constants/app_strings.dart';
import '../../notifiers/task_list_notifier.dart';

/// SettingsPage — pengaturan notifikasi, tema, dan lainnya.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (settings) => _SettingsContent(settings: settings),
      ),
    );
  }
}

class _SettingsContent extends ConsumerWidget {
  final AppSettings settings;
  const _SettingsContent({required this.settings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      children: [
        // =====================================================================
        // SEKSI: Pengaturan Notifikasi
        // =====================================================================
        _SectionHeader(title: AppStrings.settingsSection_notif),

        SwitchListTile(
          title: const Text('Smart Reminder (Adaptive)'),
          subtitle: const Text('Reminder lebih agresif jika kamu sering telat'),
          secondary: const Icon(Icons.psychology_outlined),
          value: settings.smartReminderEnabled,
          onChanged: (v) => ref
              .read(appSettingsProvider.notifier)
              .updateSettings(settings.copyWith(smartReminderEnabled: v)),
        ),

        const Divider(indent: 16, endIndent: 16),

        SwitchListTile(
          title: const Text(AppStrings.settingsNotifH3),
          subtitle: const Text('Ingatkan 3 hari sebelum deadline'),
          secondary: const Icon(Icons.notifications_outlined),
          value: settings.notifyH3,
          onChanged: (v) => ref
              .read(appSettingsProvider.notifier)
              .updateSettings(settings.copyWith(notifyH3: v)),
        ),

        SwitchListTile(
          title: const Text(AppStrings.settingsNotifH1),
          subtitle: const Text('Ingatkan 1 hari sebelum deadline'),
          secondary: const Icon(Icons.notification_important_outlined),
          value: settings.notifyH1,
          onChanged: (v) => ref
              .read(appSettingsProvider.notifier)
              .updateSettings(settings.copyWith(notifyH1: v)),
        ),

        SwitchListTile(
          title: const Text(AppStrings.settingsNotifH0),
          subtitle: const Text('Ingatkan pada hari deadline'),
          secondary: const Icon(Icons.alarm),
          value: settings.notifyH0,
          onChanged: (v) => ref
              .read(appSettingsProvider.notifier)
              .updateSettings(settings.copyWith(notifyH0: v)),
        ),

        SwitchListTile(
          title: const Text(AppStrings.settingsNotifOverdue),
          subtitle: const Text('Ingatkan jika deadline sudah terlewat'),
          secondary: const Icon(Icons.alarm_off_outlined),
          value: settings.notifyOverdue,
          onChanged: (v) => ref
              .read(appSettingsProvider.notifier)
              .updateSettings(settings.copyWith(notifyOverdue: v)),
        ),

        // Jam notifikasi harian
        ListTile(
          leading: const Icon(Icons.access_time),
          title: const Text(AppStrings.settingsNotifTime),
          subtitle: Text(
            '${settings.notifyHour.toString().padLeft(2, '0')}:'
            '${settings.notifyMinute.toString().padLeft(2, '0')}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(
                hour: settings.notifyHour,
                minute: settings.notifyMinute,
              ),
            );
            if (picked != null) {
              await ref.read(appSettingsProvider.notifier).updateSettings(
                    settings.copyWith(
                      notifyHour: picked.hour,
                      notifyMinute: picked.minute,
                    ),
                  );
            }
          },
        ),

        const Divider(),

        // =====================================================================
        // SEKSI: Kuliah
        // =====================================================================
        _SectionHeader(title: 'Kuliah'),

        ListTile(
          leading: const Icon(Icons.calendar_today_outlined),
          title: const Text('Atur Jadwal Kuliah'),
          subtitle: const Text('Input jadwal untuk deteksi bentrok deadline'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(AppRoutes.schedule),
        ),

        const Divider(),

        // =====================================================================
        // SEKSI: Data & Backup
        // =====================================================================
        _SectionHeader(title: 'Data & Backup'),

        ListTile(
          leading: const Icon(Icons.backup_outlined),
          title: const Text('Ekspor Data (Backup)'),
          subtitle: const Text('Simpan semua tugas ke file JSON'),
          onTap: () async {
            try {
              await ref.read(backupServiceProvider).exportToBackup();
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal ekspor: $e')),
                );
              }
            }
          },
        ),

        ListTile(
          leading: const Icon(Icons.restore_outlined),
          title: const Text('Impor Data (Restore)'),
          subtitle: const Text('Pulihkan tugas dari file backup'),
          onTap: () => _handleImport(context, ref),
        ),

        const Divider(),

        // =====================================================================
        // SEKSI: Tampilan
        // =====================================================================
        _SectionHeader(title: AppStrings.settingsSection_theme),

        ListTile(
          leading: const Icon(Icons.brightness_6_outlined),
          title: const Text(AppStrings.settingsTheme),
          subtitle: Text(_themeModeLabel(settings.themeMode)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showThemeDialog(context, ref, settings),
        ),

        const Divider(),

        // =====================================================================
        // SEKSI: Tentang
        // =====================================================================
        _SectionHeader(title: 'Tentang Aplikasi'),

        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('TugasPintar'),
          subtitle: const Text('Versi 1.1.0 — Smart Features Update'),
        ),

        ListTile(
          leading: const Icon(Icons.code),
          title: const Text('Dibuat dengan Flutter & ❤️'),
          subtitle: const Text('Aplikasi pengingat tugas mahasiswa pro'),
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Future<void> _handleImport(BuildContext context, WidgetRef ref) async {
    // Implementasi sederhana: minta user paste JSON atau pakai file picker
    // Untuk saat ini kita asumsikan pakai file picker sederhana jika ingin ribet,
    // tapi kita bisa pakai dialog text input untuk MVP cepat.
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Impor Backup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Tempel isi file JSON backup kamu di sini:'),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: '{ "app": "TugasPintar", ... }',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Impor'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && context.mounted) {
      try {
        final count =
            await ref.read(backupServiceProvider).importFromBackup(result);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Berhasil mengimpor $count tugas! 🎉')),
          );
          // Refresh list tugas
          ref.read(taskListProvider.notifier).refresh();
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Gagal impor: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  String _themeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return AppStrings.settingsThemeSystem;
      case ThemeMode.light:
        return AppStrings.settingsThemeLight;
      case ThemeMode.dark:
        return AppStrings.settingsThemeDark;
    }
  }

  Future<void> _showThemeDialog(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    final selected = await showDialog<ThemeMode>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Pilih Tema'),
        children: ThemeMode.values
            .map(
              (mode) => SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, mode),
                child: Row(
                  children: [
                    Icon(
                      mode == settings.themeMode
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: mode == settings.themeMode
                          ? Theme.of(ctx).colorScheme.primary
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Text(_themeModeLabel(mode)),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );

    if (selected != null) {
      ref
          .read(appSettingsProvider.notifier)
          .updateSettings(settings.copyWith(themeMode: selected));
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
