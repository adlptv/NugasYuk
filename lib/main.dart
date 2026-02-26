import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'data/models/task_model.dart';
import 'data/models/task_model.g.dart';
import 'data/models/schedule_model.dart';
import 'services/notification_service.dart';
import 'services/image_attachment_service.dart';
import 'services/smart_reminder_service.dart';
import 'data/repositories/task_repository_impl.dart';
import 'core/utils/logger.dart';

/// Entry point aplikasi TugasPintar.
///
/// Urutan inisialisasi:
/// 1. Flutter binding
/// 2. Timezone
/// 3. Hive (local database)
/// 4. Notification service
/// 5. Run app dengan ProviderScope (Riverpod)
Future<void> main() async {
  // Wajib dipanggil sebelum operasi async apa pun
  WidgetsFlutterBinding.ensureInitialized();

  // --- Inisialisasi Timezone ---
  await _initTimezone();

  // --- Inisialisasi Date Formatting (intl) ---
  await initializeDateFormatting('id_ID', null);
  AppLogger.info('✅ Date formatting (id_ID) berhasil diinisialisasi');

  // --- Inisialisasi Hive (Local Database) ---
  await _initHive();

  // --- Inisialisasi Notification Service ---
  await _initNotifications();

  // --- Inisialisasi Image Attachment Service ---
  await ImageAttachmentService.instance.initialize();

  AppLogger.info('✅ App bootstrap selesai, menjalankan TugasPintar...');

  runApp(
    // ProviderScope wajib ada di root untuk Riverpod
    const ProviderScope(
      child: TugasPintarApp(),
    ),
  );
}

/// Inisialisasi timezone dari device lokal.
Future<void> _initTimezone() async {
  try {
    tz.initializeTimeZones();
    final String timezoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneName));
    AppLogger.info('✅ Timezone berhasil diset: $timezoneName');
  } catch (e) {
    // Fallback ke Asia/Jakarta jika gagal deteksi timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    AppLogger.warning(
        '⚠️ Gagal deteksi timezone, fallback ke Asia/Jakarta: $e');
  }
}

/// Inisialisasi Hive dan daftarkan semua TypeAdapter.
Future<void> _initHive() async {
  await Hive.initFlutter();

  // Daftarkan TypeAdapter untuk semua model Hive
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(TaskModelAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(PriorityAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(TaskStatusAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(SettingsModelAdapter());
  }
  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(RepeatIntervalAdapter());
  }
  if (!Hive.isAdapterRegistered(5)) {
    Hive.registerAdapter(ScheduleModelAdapter());
  }

  // Buka box yang dibutuhkan
  await Hive.openBox<TaskModel>('tasks');
  await Hive.openBox('settings');
  await Hive.openBox<ScheduleModel>('schedules');

  AppLogger.info('✅ Hive berhasil diinisialisasi');
}

/// Inisialisasi flutter_local_notifications.
Future<void> _initNotifications() async {
  final repo = TaskRepositoryImpl();
  final smartService = SmartReminderService(repo);
  await NotificationService.instance.initialize(smartService: smartService);
  AppLogger.info(
      '✅ NotificationService berhasil diinisialisasi dengan SmartReminderService');
}
