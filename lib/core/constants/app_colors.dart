import 'package:flutter/material.dart';

/// AppColors — semua warna aplikasi TugasPintar.
/// Menggunakan Material 3 ColorScheme.fromSeed, sehingga
/// JANGAN hardcode warna langsung di widget — selalu gunakan
/// Theme.of(context).colorScheme.xxx untuk adaptive dark/light.
///
/// Konstanta di sini hanya untuk seed dan warna semantik spesifik.
abstract class AppColors {
  // Seed color untuk Material 3 — biru akademik
  static const Color primarySeed = Color(0xFF3D6FE0);

  // Priority colors (semantic, tidak berubah di dark mode)
  static const Color priorityLow = Color(0xFF4CAF50); // hijau
  static const Color priorityMedium = Color(0xFFFF9800); // oranye
  static const Color priorityHigh = Color(0xFFF44336); // merah

  // Status colors
  static const Color statusActive = Color(0xFF2196F3); // biru
  static const Color statusCompleted = Color(0xFF4CAF50); // hijau
  static const Color statusOverdue = Color(0xFFF44336); // merah

  // Countdown colors
  static const Color countdownSafe = Color(0xFF4CAF50); // > 3 hari
  static const Color countdownWarning = Color(0xFFFF9800); // 1-3 hari
  static const Color countdownDanger = Color(0xFFF44336); // < 1 hari / overdue

  /// Menghasilkan warna konsisten dari nama mata kuliah.
  static Color getCourseColor(String? courseName) {
    if (courseName == null || courseName.isEmpty) return Colors.grey;
    final hash = courseName.hashCode;
    final hues = [210, 260, 340, 40, 150, 20]; // Berbagai warna ceria
    final hue = hues[hash.abs() % hues.length];
    return HSLColor.fromAHSL(1.0, hue.toDouble(), 0.6, 0.5).toColor();
  }
}
