import 'dart:io';
import 'package:flutter/material.dart';

import '../pages/photo_viewer/photo_viewer_page.dart';

/// Widget section untuk menampilkan dan mengelola foto lampiran tugas.
///
/// Mode:
/// - **editable**: bisa tambah/hapus foto (untuk AddEditTaskPage)
/// - **readonly**: hanya bisa lihat & zoom (untuk TaskDetailPage)
class AttachmentSection extends StatelessWidget {
  /// Daftar path foto
  final List<String> attachmentPaths;

  /// Callback saat user minta tambah foto
  final VoidCallback? onAddPhoto;

  /// Callback saat user minta hapus foto (index)
  final Function(int index)? onDeletePhoto;

  /// Mode editable (tambah/hapus) atau readonly (lihat saja)
  final bool editable;

  /// Judul task (untuk photo viewer)
  final String? taskTitle;

  /// Batas maksimal foto
  static const int maxPhotos = 5;

  const AttachmentSection({
    super.key,
    required this.attachmentPaths,
    this.onAddPhoto,
    this.onDeletePhoto,
    this.editable = true,
    this.taskTitle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasPhotos = attachmentPaths.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Header ---
        Row(
          children: [
            Icon(
              Icons.photo_camera_outlined,
              color: colorScheme.primary,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Foto Lampiran',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(width: 8),
            if (hasPhotos)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${attachmentPaths.length}/$maxPhotos',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: 10),

        if (!hasPhotos && !editable)
          // Readonly kosong
          _buildEmptyReadonly(colorScheme)
        else
          // Grid foto
          _buildPhotoGrid(context, colorScheme),
      ],
    );
  }

  Widget _buildEmptyReadonly(ColorScheme colorScheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.no_photography_outlined,
            size: 32,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
          ),
          const SizedBox(height: 8),
          Text(
            'Tidak ada foto lampiran',
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoGrid(BuildContext context, ColorScheme colorScheme) {
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: attachmentPaths.length +
            (editable && attachmentPaths.length < maxPhotos ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          // Tombol tambah foto (terakhir)
          if (index == attachmentPaths.length) {
            return _buildAddButton(colorScheme);
          }

          // Foto thumbnail
          return _buildPhotoThumbnail(context, index, colorScheme);
        },
      ),
    );
  }

  Widget _buildAddButton(ColorScheme colorScheme) {
    return GestureDetector(
      onTap: onAddPhoto,
      child: Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.4),
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_a_photo_rounded,
              size: 28,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 6),
            Text(
              'Tambah',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoThumbnail(
    BuildContext context,
    int index,
    ColorScheme colorScheme,
  ) {
    final path = attachmentPaths[index];
    final file = File(path);
    final exists = file.existsSync();

    return GestureDetector(
      onTap: () {
        // Buka photo viewer fullscreen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PhotoViewerPage(
              imagePaths: attachmentPaths,
              initialIndex: index,
              taskTitle: taskTitle,
              onDelete: editable ? onDeletePhoto : null,
            ),
          ),
        );
      },
      child: Container(
        width: 110,
        height: 110,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Foto
              if (exists)
                Image.file(
                  file,
                  fit: BoxFit.cover,
                  cacheWidth: 300, // Optimize memory
                  errorBuilder: (_, __, ___) => _buildBrokenImage(colorScheme),
                )
              else
                _buildBrokenImage(colorScheme),

              // Overlay gradient bawah
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.5),
                      ],
                    ),
                  ),
                ),
              ),

              // Zoom icon
              Positioned(
                bottom: 4,
                right: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.zoom_in_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),

              // Tombol hapus (editable mode)
              if (editable)
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => onDeletePhoto?.call(index),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

              // Index badge
              Positioned(
                bottom: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black38,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBrokenImage(ColorScheme colorScheme) {
    return Container(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.broken_image_outlined,
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
