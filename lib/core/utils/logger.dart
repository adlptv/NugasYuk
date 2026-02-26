/// Simple logger untuk TugasPintar.
/// Di production, log tidak dicetak (kecuali level error).
/// Di development, semua level dicetak lengkap dengan timestamp.
///
/// Penggunaan:
/// ```dart
/// AppLogger.info('Task berhasil disimpan');
/// AppLogger.warning('Timezone tidak terdeteksi, menggunakan fallback');
/// AppLogger.error('Gagal membuka Hive box', error, stackTrace);
/// ```
abstract class AppLogger {
  // Set ke false untuk production build
  static const bool _debugMode = bool.fromEnvironment(
    'DEBUG_LOGGING',
    defaultValue: true, // change ke false saat release
  );

  static void info(String message) {
    if (_debugMode) {
      // ignore: avoid_print
      print('[INFO] ${_timestamp()} $message');
    }
  }

  static void warning(String message) {
    if (_debugMode) {
      // ignore: avoid_print
      print('[WARN] ${_timestamp()} $message');
    }
  }

  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    // Error selalu di-log bahkan di production
    // ignore: avoid_print
    print('[ERROR] ${_timestamp()} $message');
    if (error != null) {
      // ignore: avoid_print
      print('[ERROR] Detail: $error');
    }
    if (stackTrace != null && _debugMode) {
      // ignore: avoid_print
      print('[ERROR] Stack: $stackTrace');
    }
  }

  static String _timestamp() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';
  }
}
