import 'package:flutter/material.dart';

/// Entity AppSettings — pengaturan aplikasi yang disimpan lokal.
class AppSettings {
  /// Aktifkan reminder H-3
  final bool notifyH3;

  /// Aktifkan reminder H-1
  final bool notifyH1;

  /// Aktifkan reminder H-0 (hari H)
  final bool notifyH0;

  /// Aktifkan reminder overdue
  final bool notifyOverdue;

  /// Jam notifikasi harian (0-23), default = 8
  final int notifyHour;

  /// Menit notifikasi harian (0-59), default = 0
  final int notifyMinute;

  /// Tema aplikasi: system / light / dark
  final ThemeMode themeMode;

  /// Apakah user sudah melalui onboarding
  final bool isOnboardingDone;

  /// Daftar mata kuliah yang sering dipakai (untuk autocomplete)
  final List<String> favoriteCourses;

  /// Smart Reminder aktif — adaptive notification based on user behavior
  final bool smartReminderEnabled;

  const AppSettings({
    this.notifyH3 = true,
    this.notifyH1 = true,
    this.notifyH0 = true,
    this.notifyOverdue = true,
    this.notifyHour = 8,
    this.notifyMinute = 0,
    this.themeMode = ThemeMode.system,
    this.isOnboardingDone = false,
    this.favoriteCourses = const [],
    this.smartReminderEnabled = true,
  });

  /// Default settings
  static const AppSettings defaults = AppSettings();

  AppSettings copyWith({
    bool? notifyH3,
    bool? notifyH1,
    bool? notifyH0,
    bool? notifyOverdue,
    int? notifyHour,
    int? notifyMinute,
    ThemeMode? themeMode,
    bool? isOnboardingDone,
    List<String>? favoriteCourses,
    bool? smartReminderEnabled,
  }) {
    return AppSettings(
      notifyH3: notifyH3 ?? this.notifyH3,
      notifyH1: notifyH1 ?? this.notifyH1,
      notifyH0: notifyH0 ?? this.notifyH0,
      notifyOverdue: notifyOverdue ?? this.notifyOverdue,
      notifyHour: notifyHour ?? this.notifyHour,
      notifyMinute: notifyMinute ?? this.notifyMinute,
      themeMode: themeMode ?? this.themeMode,
      isOnboardingDone: isOnboardingDone ?? this.isOnboardingDone,
      favoriteCourses: favoriteCourses ?? this.favoriteCourses,
      smartReminderEnabled: smartReminderEnabled ?? this.smartReminderEnabled,
    );
  }
}
