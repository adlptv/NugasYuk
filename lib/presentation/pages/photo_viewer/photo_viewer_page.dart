import 'dart:io';
import 'package:flutter/material.dart';

/// PhotoViewerPage — halaman fullscreen untuk melihat dan zoom foto.
///
/// Fitur:
/// - Pinch to zoom (InteractiveViewer)
/// - Swipe horizontal antar foto (jika multiple)
/// - Double tap to zoom
/// - Tombol share & delete
class PhotoViewerPage extends StatefulWidget {
  final List<String> imagePaths;
  final int initialIndex;
  final String? taskTitle;
  final Function(int index)? onDelete;

  const PhotoViewerPage({
    super.key,
    required this.imagePaths,
    this.initialIndex = 0,
    this.taskTitle,
    this.onDelete,
  });

  @override
  State<PhotoViewerPage> createState() => _PhotoViewerPageState();
}

class _PhotoViewerPageState extends State<PhotoViewerPage> {
  late PageController _pageController;
  late int _currentIndex;
  final _transformControllers = <int, TransformationController>{};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final c in _transformControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  TransformationController _getTransformController(int index) {
    return _transformControllers.putIfAbsent(
      index,
      () => TransformationController(),
    );
  }

  void _onDoubleTap(int index) {
    final controller = _getTransformController(index);
    final currentScale = controller.value.getMaxScaleOnAxis();

    if (currentScale > 1.5) {
      // Zoom out
      controller.value = Matrix4.identity();
    } else {
      // Zoom in 3x
      controller.value = Matrix4.identity()..scale(3.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.dark().copyWith(
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.black54,
          elevation: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.taskTitle != null)
                Text(
                  widget.taskTitle!,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500),
                ),
              if (widget.imagePaths.length > 1)
                Text(
                  '${_currentIndex + 1} / ${widget.imagePaths.length}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
            ],
          ),
          actions: [
            if (widget.onDelete != null)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Hapus foto',
                onPressed: () => _confirmDelete(context),
              ),
          ],
        ),
        body: Stack(
          children: [
            // Photo viewer with PageView
            PageView.builder(
              controller: _pageController,
              itemCount: widget.imagePaths.length,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemBuilder: (context, index) {
                final path = widget.imagePaths[index];
                final file = File(path);
                final controller = _getTransformController(index);

                return GestureDetector(
                  onDoubleTap: () => _onDoubleTap(index),
                  child: InteractiveViewer(
                    transformationController: controller,
                    minScale: 0.5,
                    maxScale: 5.0,
                    child: Center(
                      child: file.existsSync()
                          ? Image.file(
                              file,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) =>
                                  _buildErrorPlaceholder(),
                            )
                          : _buildErrorPlaceholder(),
                    ),
                  ),
                );
              },
            ),

            // Page indicator dots (if multiple photos)
            if (widget.imagePaths.length > 1)
              Positioned(
                bottom: 32,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.imagePaths.length,
                    (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: index == _currentIndex ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: index == _currentIndex
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),

            // Zoom hint
            Positioned(
              bottom: 64,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedOpacity(
                  opacity: 1.0,
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Cubit dua jari untuk zoom • Tap 2x untuk perbesar',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.broken_image_outlined,
          size: 64,
          color: Colors.white.withValues(alpha: 0.5),
        ),
        const SizedBox(height: 12),
        Text(
          'Foto tidak ditemukan',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Foto?'),
        content: const Text('Foto ini akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      widget.onDelete?.call(_currentIndex);
      if (widget.imagePaths.length <= 1) {
        Navigator.pop(context);
      } else {
        setState(() {
          if (_currentIndex >= widget.imagePaths.length - 1) {
            _currentIndex = widget.imagePaths.length - 2;
          }
        });
      }
    }
  }
}
