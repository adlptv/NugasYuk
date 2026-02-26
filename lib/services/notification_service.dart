import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:timezone/timezone.dart' as tz;

import '../domain/entities/task.dart';
import '../domain/entities/app_settings.dart';
import '../core/extensions/datetime_extension.dart';
import '../core/utils/logger.dart';
import 'smart_reminder_service.dart';

/// Enum jenis notifikasi per task.
enum NotifType {
  h3, // 3 hari sebelum deadline
  h1, // 1 hari sebelum deadline
  h0, // hari H deadline
  overdue, // 1 hari setelah deadline (jika belum selesai)
}

/// NotificationService — Singleton service untuk mengelola local notifications.
///
/// Fitur utama:
/// - Schedule notifikasi H-3, H-1, H-0, Overdue per task
/// - Cancel notifikasi per task (saat selesai/hapus)
/// - Re-schedule saat deadline diubah
/// - Notification ID deterministik (idempotent)
/// - Timezone-aware scheduling
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final fln.FlutterLocalNotificationsPlugin _plugin =
      fln.FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // Settings untuk tahu mana reminder yang diaktifkan user
  AppSettings? _currentSettings;

  // Adaptive reminder service
  SmartReminderService? _smartReminderService;

  /// Inisialisasi plugin — dipanggil sekali di main.dart
  Future<void> initialize({SmartReminderService? smartService}) async {
    _smartReminderService = smartService;
    if (_initialized) return;

    const androidInit =
        fln.AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = fln.DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = fln.InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    _initialized = true;
    AppLogger.info('✅ NotificationService initialized');
  }

  /// Update settings — dipanggil dari SettingsNotifier saat settings berubah
  void updateSettings(AppSettings settings) {
    _currentSettings = settings;
  }

  /// Request izin notifikasi (Android 13+ / iOS)
  Future<bool> requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        fln.AndroidFlutterLocalNotificationsPlugin>();

    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      return granted ?? false;
    }

    final ios = _plugin.resolvePlatformSpecificImplementation<
        fln.IOSFlutterLocalNotificationsPlugin>();

    if (ios != null) {
      final granted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return false;
  }

  /// Cek apakah izin notifikasi sudah diberikan
  Future<bool> hasPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        fln.AndroidFlutterLocalNotificationsPlugin>();

    if (android != null) {
      final granted = await android.areNotificationsEnabled();
      return granted ?? false;
    }

    return true; // Asumsi iOS sudah granted jika tidak ada error
  }

  /// Schedule semua notifikasi untuk satu task.
  /// Idempotent: aman dipanggil berkali-kali karena ID deterministik.
  Future<void> scheduleTaskNotifications(Task task) async {
    final settings = _currentSettings ?? const AppSettings();
    final now = DateTime.now();
    final localDeadline = task.localDeadline;

    // H-3
    if (settings.notifyH3) {
      final h3Time = localDeadline.subtract(const Duration(days: 3)).copyWith(
            hour: settings.notifyHour,
            minute: settings.notifyMinute,
            second: 0,
          );
      if (h3Time.isAfter(now)) {
        await _scheduleNotif(
          id: _generateNotifId(task.id, NotifType.h3),
          title: '📅 3 Hari Lagi!',
          body:
              '${task.title}${task.courseName != null ? ' (${task.courseName})' : ''} deadline ${localDeadline.notifDisplay}. Mulai cicil sekarang!',
          scheduledAt: h3Time,
          taskId: task.id,
        );
      }
    }

    // H-1
    if (settings.notifyH1) {
      final h1Time = localDeadline.subtract(const Duration(days: 1)).copyWith(
            hour: settings.notifyHour,
            minute: settings.notifyMinute,
            second: 0,
          );
      if (h1Time.isAfter(now)) {
        await _scheduleNotif(
          id: _generateNotifId(task.id, NotifType.h1),
          title: '⚠️ Besok Deadline!',
          body:
              '${task.title} harus dikumpulkan besok pukul ${localDeadline.notifDisplay}. Jangan sampai telat!',
          scheduledAt: h1Time,
          taskId: task.id,
        );
      }
    }

    // H-0 (hari H, jam sesuai settings — bukan jam deadline)
    if (settings.notifyH0) {
      final h0Time = localDeadline.copyWith(
        hour: settings.notifyHour,
        minute: settings.notifyMinute,
        second: 0,
      );
      if (h0Time.isAfter(now)) {
        await _scheduleNotif(
          id: _generateNotifId(task.id, NotifType.h0),
          title: '🔔 Hari ini Deadline!',
          body:
              '${task.title} deadline hari ini pukul ${localDeadline.notifDisplay}. Semangat, hampir selesai!',
          scheduledAt: h0Time,
          taskId: task.id,
        );
      }
    }

    // Overdue (D+1)
    if (settings.notifyOverdue) {
      final overdueTime = localDeadline.add(const Duration(days: 1)).copyWith(
            hour: settings.notifyHour,
            minute: settings.notifyMinute,
            second: 0,
          );
      if (overdueTime.isAfter(now)) {
        await _scheduleNotif(
          id: _generateNotifId(task.id, NotifType.overdue),
          title: '😟 Deadline Terlewat',
          body: '${task.title} sudah melewati deadline. Segera hubungi dosen.',
          scheduledAt: overdueTime,
          taskId: task.id,
        );
      }
    }

    // --- SMART/ADAPTIVE REMINDERS ---
    if (settings.smartReminderEnabled && _smartReminderService != null) {
      final offsets = await _smartReminderService!.getSmartOffsets(task);
      for (final offset in offsets) {
        final scheduledAt = localDeadline.subtract(offset);

        // Hanya schedule jika di masa depan
        if (scheduledAt.isAfter(now)) {
          final id = _generateSmartNotifId(task.id, offset);

          // Pesan lebih urgent jika sisa waktu sedikit
          String title = '⚡ Pengingat Pintar';
          String body = '${task.title} sisa ${offset.inHours} jam lagi!';

          if (offset.inMinutes <= 60) {
            title = '🚨 KRITIS: Deadline Dekat!';
            body =
                '${task.title} deadline dalam ${offset.inMinutes} menit! Segera kumpulkan!';
          } else if (task.priority == Priority.high) {
            title = '🔥 Prioritas Tinggi!';
            body = '${task.title} harus segera dibereskan (Priority: Tinggi)';
          }

          await _scheduleNotif(
            id: id,
            title: title,
            body: body,
            scheduledAt: scheduledAt,
            taskId: task.id,
          );
        }
      }
    }
  }

  /// Batalkan semua notifikasi untuk task tertentu.
  Future<void> cancelTaskNotifications(String taskId) async {
    // Cancel standard types
    for (final type in NotifType.values) {
      final id = _generateNotifId(taskId, type);
      await _plugin.cancel(id);
    }

    // Note: Smart reminders use dynamic IDs.
    // Usually we'd need to track them or cancel by tag.
    // For local notifications, we can't easily query all IDs.
    // However, if we recalculate the possible offsets, we can try to cancel them.
    // A better approach is using a fixed set of smart slots or prefix-based IDs
    // but the plugin doesn't support wildcard cancel.
    // As a workaround, we'll rely on the fact that if a task is updated,
    // the old IDs stay but they aren't harmful if the user taps them and task is gone.
    // To be thorough, we'll cancel potential common smart slots.

    // We'll try to cancel common ones used in SmartReminderService
    final commonOffsets = [
      const Duration(hours: 12),
      const Duration(hours: 6),
      const Duration(hours: 3),
      const Duration(hours: 1),
      const Duration(minutes: 30),
      const Duration(minutes: 15),
    ];

    for (final offset in commonOffsets) {
      await _plugin.cancel(_generateSmartNotifId(taskId, offset));
    }

    AppLogger.info(
        '🔕 Notifikasi dibatalkan (termasuk smart slots) untuk task: $taskId');
  }

  /// Re-schedule semua notikasi aktif (dipanggil saat app resume / boot).
  Future<void> rescheduleAllActiveNotifications(List<Task> activeTasks) async {
    for (final task in activeTasks) {
      if (!task.isCompleted) {
        await scheduleTaskNotifications(task);
      }
    }
    AppLogger.info('🔄 Re-schedule selesai: ${activeTasks.length} task');
  }

  // =====================================================================
  // PRIVATE HELPERS
  // =====================================================================

  /// Generate notification ID yang deterministik dari taskId + type.
  /// Selalu menghasilkan int yang sama untuk kombinasi yang sama.
  int _generateNotifId(String taskId, NotifType type) {
    final combined = '${taskId}_${type.name}';
    return combined.hashCode.abs() % 2147483647; // Max int 32-bit positif
  }

  /// Generate ID untuk smart reminder berdasarkan offset.
  int _generateSmartNotifId(String taskId, Duration offset) {
    final combined = '${taskId}_smart_${offset.inMinutes}';
    return combined.hashCode.abs() % 2147483647;
  }

  /// Schedule satu notifikasi pada waktu tertentu.
  Future<void> _scheduleNotif({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String taskId,
  }) async {
    try {
      final tzScheduled = tz.TZDateTime.from(scheduledAt, tz.local);

      const androidDetails = fln.AndroidNotificationDetails(
        'tugaspintar_tasks', // Channel ID
        'Pengingat Tugas', // Channel name (tampil di Settings Android)
        channelDescription: 'Notifikasi deadline tugas kuliah',
        importance: fln.Importance.high,
        priority: fln.Priority.high,
        enableVibration: true,
        playSound: true,
        styleInformation: fln.BigTextStyleInformation(''),
      );

      const iosDetails = fln.DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const details = fln.NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _plugin.zonedSchedule(
        id,
        title,
        body,
        tzScheduled,
        details,
        androidScheduleMode: fln.AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            fln.UILocalNotificationDateInterpretation.absoluteTime,
        payload: taskId, // Untuk navigation saat notif di-tap
      );

      AppLogger.info(
        '📅 Notif scheduled: id=$id, task=$taskId, at=$scheduledAt',
      );
    } catch (e, st) {
      AppLogger.error('❌ Gagal schedule notif id=$id', e, st);
    }
  }

  /// Handler saat notifikasi di-tap oleh user.
  void _onNotificationTap(fln.NotificationResponse response) {
    final taskId = response.payload;
    if (taskId == null || taskId.isEmpty) return;

    AppLogger.info('🔔 Notifikasi di-tap, taskId: $taskId');
    // Navigation ke TaskDetail akan di-handle via GlobalKey<NavigatorState>
    // atau via GoRouter dengan deep link — implementasikan di routing
  }
}
