import 'dart:io';
import 'package:path_provider/path_provider.dart';

import '../core/utils/logger.dart';

/// Service untuk mengelola foto lampiran tugas.
///
/// Fitur:
/// - Simpan foto ke app directory (offline-first)
/// - Hapus foto saat task dihapus
/// - Validasi file masih ada
class ImageAttachmentService {
  static final ImageAttachmentService instance = ImageAttachmentService._();
  ImageAttachmentService._();

  /// Direktori penyimpanan foto lampiran
  static Directory? _attachmentDir;

  /// Inisialisasi — panggil sekali saat app start
  Future<void> initialize() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    _attachmentDir = Directory('${appDocDir.path}/attachments');
    if (!await _attachmentDir!.exists()) {
      await _attachmentDir!.create(recursive: true);
    }
    AppLogger.info(
        '✅ ImageAttachmentService initialized: ${_attachmentDir!.path}');
  }

  /// Dapatkan path attachment directory
  String get attachmentDirPath => _attachmentDir?.path ?? '';

  /// Simpan foto dari path sumber ke attachment directory.
  /// Returns: path file baru yang tersimpan
  Future<String> saveImage(String sourcePath, String taskId) async {
    if (_attachmentDir == null) await initialize();

    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw Exception('File sumber tidak ditemukan: $sourcePath');
    }

    // Buat subdirectory per task
    final taskDir = Directory('${_attachmentDir!.path}/$taskId');
    if (!await taskDir.exists()) {
      await taskDir.create(recursive: true);
    }

    // Generate nama file unik
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = sourcePath.split('.').last.toLowerCase();
    final newFileName = 'photo_$timestamp.$extension';
    final newPath = '${taskDir.path}/$newFileName';

    // Copy file
    await sourceFile.copy(newPath);
    AppLogger.info('📸 Foto disimpan: $newPath');

    return newPath;
  }

  /// Hapus satu foto
  Future<void> deleteImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
        AppLogger.info('🗑️ Foto dihapus: $imagePath');
      }
    } catch (e) {
      AppLogger.error('⚠️ Gagal hapus foto: $imagePath', e);
    }
  }

  /// Hapus semua foto untuk sebuah task
  Future<void> deleteAllForTask(String taskId) async {
    if (_attachmentDir == null) return;
    try {
      final taskDir = Directory('${_attachmentDir!.path}/$taskId');
      if (await taskDir.exists()) {
        await taskDir.delete(recursive: true);
        AppLogger.info('🗑️ Semua foto task $taskId dihapus');
      }
    } catch (e) {
      AppLogger.error('⚠️ Gagal hapus folder foto task $taskId', e);
    }
  }

  /// Cek apakah file foto masih ada
  Future<bool> imageExists(String imagePath) async {
    return File(imagePath).exists();
  }

  /// Filter hanya path yang file-nya masih ada
  Future<List<String>> getValidPaths(List<String> paths) async {
    final valid = <String>[];
    for (final path in paths) {
      if (await imageExists(path)) {
        valid.add(path);
      }
    }
    return valid;
  }

  /// Format ukuran file ke string readable
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
