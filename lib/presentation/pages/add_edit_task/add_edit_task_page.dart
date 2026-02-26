import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

import '../../../domain/entities/task.dart';
import '../../notifiers/task_list_notifier.dart';
import '../../../core/constants/app_strings.dart';
import '../../../services/image_attachment_service.dart';
import '../../widgets/attachment_section.dart';

// =====================================================================
// STATE untuk AddEditTaskPage
// =====================================================================

class AddEditTaskState {
  final bool isLoading;
  final String? errorMessage;
  final bool isSaved;

  const AddEditTaskState({
    this.isLoading = false,
    this.errorMessage,
    this.isSaved = false,
  });
}

/// AddEditTaskPage — form tambah/edit tugas.
///
/// Jika [taskToEdit] null → mode Tambah
/// Jika [taskToEdit] tidak null → mode Edit (form pre-filled)
class AddEditTaskPage extends ConsumerStatefulWidget {
  final Task? taskToEdit;

  const AddEditTaskPage({super.key, this.taskToEdit});

  @override
  ConsumerState<AddEditTaskPage> createState() => _AddEditTaskPageState();
}

class _AddEditTaskPageState extends ConsumerState<AddEditTaskPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late final TextEditingController _titleController;
  late final TextEditingController _courseController;
  late final TextEditingController _notesController;

  // State
  DateTime? _selectedDeadline;
  Priority _selectedPriority = Priority.medium;
  RepeatInterval _selectedRepeat = RepeatInterval.none;
  final TextEditingController _tagsController = TextEditingController();
  bool _isGroupTask = false;
  int _estimatedDuration = 60;
  int _progress = 0;
  bool _isLoading = false;

  // Foto lampiran
  List<String> _attachmentPaths = [];

  bool get _isEditMode => widget.taskToEdit != null;

  @override
  void initState() {
    super.initState();

    final task = widget.taskToEdit;
    _titleController = TextEditingController(text: task?.title ?? '');
    _courseController = TextEditingController(text: task?.courseName ?? '');
    _notesController = TextEditingController(text: task?.notes ?? '');
    _selectedDeadline = task?.localDeadline;
    _selectedPriority = task?.priority ?? Priority.medium;
    _selectedRepeat = task?.repeatInterval ?? RepeatInterval.none;
    _tagsController.text = task?.tags.join(', ') ?? '';
    _isGroupTask = task?.isGroupTask ?? false;
    _estimatedDuration = task?.estimatedDuration ?? 60;
    _progress = task?.progress ?? 0;
    _attachmentPaths = List.from(task?.attachmentPaths ?? []);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _courseController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditMode ? AppStrings.editTaskTitle : AppStrings.addTaskTitle,
        ),
        actions: [
          // Tombol simpan di AppBar
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _isLoading
                ? const Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : FilledButton(
                    onPressed: _onSave,
                    child: const Text(AppStrings.buttonSave),
                  ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // --- Judul Tugas ---
            _buildSectionLabel(context, 'Judul Tugas', required: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              autofocus: !_isEditMode,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 100,
              decoration: const InputDecoration(
                hintText: AppStrings.fieldTaskNameHint,
                prefixIcon: Icon(Icons.edit_note),
                counterText: '',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return AppStrings.fieldTaskNameError;
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            // --- Mata Kuliah ---
            _buildSectionLabel(context, 'Mata Kuliah'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _courseController,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              decoration: const InputDecoration(
                hintText: AppStrings.fieldCourseHint,
                prefixIcon: Icon(Icons.school_outlined),
                counterText: '',
              ),
            ),

            const SizedBox(height: 20),

            // --- Deadline ---
            _buildSectionLabel(context, 'Deadline', required: true),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickDeadline,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _selectedDeadline == null
                        ? colorScheme.error
                        : colorScheme.outlineVariant,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedDeadline != null
                            ? DateFormat(
                                "EEEE, d MMM yyyy 'pukul' HH:mm",
                                'id_ID',
                              ).format(_selectedDeadline!)
                            : 'Pilih tanggal & jam deadline',
                        style: textTheme.bodyLarge?.copyWith(
                          color: _selectedDeadline != null
                              ? colorScheme.onSurface
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            if (_selectedDeadline == null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 12),
                child: Text(
                  AppStrings.fieldDeadlineError,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // --- Prioritas ---
            _buildSectionLabel(context, 'Prioritas'),
            const SizedBox(height: 8),
            SegmentedButton<Priority>(
              segments: Priority.values
                  .map(
                    (p) => ButtonSegment(
                      value: p,
                      label: Text(p.label),
                      icon: Icon(Icons.circle, color: p.color, size: 12),
                    ),
                  )
                  .toList(),
              selected: {_selectedPriority},
              onSelectionChanged: (set) =>
                  setState(() => _selectedPriority = set.first),
            ),

            const SizedBox(height: 20),

            // --- Pengulangan Tugas 🔁 ---
            _buildSectionLabel(context, 'Pengulangan Tugas'),
            const SizedBox(height: 8),
            DropdownButtonFormField<RepeatInterval>(
              value: _selectedRepeat,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.repeat_rounded),
              ),
              items: RepeatInterval.values
                  .map(
                    (r) => DropdownMenuItem(
                      value: r,
                      child: Text(r.label),
                    ),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedRepeat = v);
              },
            ),

            const SizedBox(height: 20),

            // --- Tag & Group Task 🏷️ ---
            _buildSectionLabel(context, 'Tag & Kolaborasi'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _tagsController,
              decoration: const InputDecoration(
                hintText: 'Misal: Praktikum, Laporan, Penting',
                prefixIcon: Icon(Icons.label_outline_rounded),
                labelText: 'Tag (pisahkan dengan koma)',
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Tugas Kelompok (Shared)'),
              subtitle: const Text('Berikan tanda tugas tim'),
              secondary: const Icon(Icons.groups_outlined),
              value: _isGroupTask,
              onChanged: (v) => setState(() => _isGroupTask = v),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 12),

            const SizedBox(height: 20),

            // --- AI & Progres 🧠 ---
            _buildSectionLabel(context, 'AI & Progres'),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              elevation: 0,
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined, size: 20),
                        const SizedBox(width: 12),
                        const Expanded(child: Text('Estimasi Durasi')),
                        Text(
                          '${_estimatedDuration ~/ 60}j ${_estimatedDuration % 60}m',
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _estimatedDuration.toDouble(),
                      min: 15,
                      max: 480, // Cap 8 jam
                      divisions: 31, // Step 15 menit: (480-15)/15 = 31
                      label:
                          '${_estimatedDuration ~/ 60}j ${_estimatedDuration % 60}m',
                      onChanged: (v) =>
                          setState(() => _estimatedDuration = v.toInt()),
                    ),
                    const Divider(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.analytics_outlined, size: 20),
                        const SizedBox(width: 12),
                        const Expanded(child: Text('Progres Pengerjaan')),
                        Text(
                          '$_progress%',
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _progress.toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 20, // Step 5%
                      label: '$_progress%',
                      activeColor: colorScheme.secondary,
                      onChanged: (v) => setState(() => _progress = v.toInt()),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- Join Group Task ---
            _buildSectionLabel(context, 'Gabung Tugas Kelompok'),
            const SizedBox(height: 8),
            TextFormField(
              decoration: InputDecoration(
                hintText: 'Tempel kode tugas kelompok di sini',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.paste_rounded),
                  tooltip: 'Tempel Tugas Kelompok',
                  onPressed: () => _importFromClipboard(context),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- Foto Lampiran 📸 ---
            AttachmentSection(
              attachmentPaths: _attachmentPaths,
              editable: true,
              taskTitle: _titleController.text.isNotEmpty
                  ? _titleController.text
                  : null,
              onAddPhoto: _pickPhoto,
              onDeletePhoto: _removePhoto,
            ),

            const SizedBox(height: 20),

            // --- Catatan ---
            _buildSectionLabel(context, 'Catatan (opsional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              maxLines: 4,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: AppStrings.fieldNotesHint,
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 32),

            // --- Tombol Simpan (bawah, untuk kemudahan akses) ---
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isLoading ? null : _onSave,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(AppStrings.buttonSave),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(
    BuildContext context,
    String label, {
    bool required = false,
  }) {
    return Row(
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        if (required)
          Text(
            ' *',
            style: TextStyle(
              color: Theme.of(context).colorScheme.error,
              fontWeight: FontWeight.bold,
            ),
          ),
      ],
    );
  }

  /// Pilih foto dari kamera atau galeri
  Future<void> _pickPhoto() async {
    if (_attachmentPaths.length >= AttachmentSection.maxPhotos) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Maksimal ${AttachmentSection.maxPhotos} foto'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Tampilkan bottom sheet pilihan sumber foto
    final source = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(ctx)
                      .colorScheme
                      .onSurfaceVariant
                      .withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih Sumber Foto',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(ctx).colorScheme.primaryContainer,
                  child: Icon(
                    Icons.camera_alt_rounded,
                    color: Theme.of(ctx).colorScheme.onPrimaryContainer,
                  ),
                ),
                title: const Text('Kamera'),
                subtitle: const Text('Foto papan tulis / instruksi'),
                onTap: () => Navigator.pop(ctx, 'camera'),
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(ctx).colorScheme.secondaryContainer,
                  child: Icon(
                    Icons.photo_library_rounded,
                    color: Theme.of(ctx).colorScheme.onSecondaryContainer,
                  ),
                ),
                title: const Text('Galeri'),
                subtitle: const Text('Pilih dari galeri foto'),
                onTap: () => Navigator.pop(ctx, 'gallery'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    if (source == null || !mounted) return;

    // Pick image menggunakan file picker platform
    try {
      String? pickedPath;

      if (Platform.isAndroid || Platform.isIOS) {
        // Gunakan intent / UIImagePickerController melalui method channel
        // Untuk simplicity, kita pakai file picker approach
        pickedPath = await _pickImageNative(source);
      }

      if (pickedPath != null && pickedPath.isNotEmpty && mounted) {
        // Simpan ke attachment directory
        final taskId = widget.taskToEdit?.id ??
            'new_task_${DateTime.now().millisecondsSinceEpoch}';
        final savedPath = await ImageAttachmentService.instance.saveImage(
          pickedPath,
          taskId,
        );

        setState(() {
          _attachmentPaths.add(savedPath);
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('📸 Foto berhasil ditambahkan!'),
            backgroundColor: const Color(0xFF4CAF50),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil foto: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Pick image menggunakan image_picker
  Future<String?> _pickImageNative(String source) async {
    final picker = ImagePicker();
    final imageSource =
        source == 'camera' ? ImageSource.camera : ImageSource.gallery;

    final pickedFile = await picker.pickImage(
      source: imageSource,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    return pickedFile?.path;
  }

  /// Hapus foto dari daftar
  void _removePhoto(int index) {
    if (index < 0 || index >= _attachmentPaths.length) return;

    final path = _attachmentPaths[index];
    setState(() {
      _attachmentPaths.removeAt(index);
    });

    // Hapus file fisik
    ImageAttachmentService.instance.deleteImage(path);
  }

  /// Buka date & time picker
  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final initialDate = _selectedDeadline ?? now.add(const Duration(days: 1));

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Pilih Tanggal Deadline',
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDeadline ?? initialDate),
      helpText: 'Pilih Jam Deadline',
    );

    if (time == null || !mounted) return;

    setState(() {
      _selectedDeadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  /// Validasi dan simpan/update tugas
  Future<void> _onSave() async {
    // Validasi form
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid || _selectedDeadline == null) {
      // Paksa tampilkan error deadline
      setState(() {});
      return;
    }

    // Validasi deadline minimal 30 menit dari sekarang
    final minDeadline = DateTime.now().add(const Duration(minutes: 30));
    if (_selectedDeadline!.isBefore(minDeadline)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deadline harus lebih dari 30 menit dari sekarang'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final task = widget.taskToEdit; // Define task here
    final tags = _tagsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    try {
      if (task != null) {
        // Mode Edit
        await ref.read(taskListProvider.notifier).updateTask(
              original: task, // Use task here
              title: _titleController.text,
              deadline: _selectedDeadline!,
              courseName: _courseController.text.isEmpty
                  ? null
                  : _courseController.text,
              priority: _selectedPriority,
              notes:
                  _notesController.text.isEmpty ? null : _notesController.text,
              repeatInterval: _selectedRepeat,
              tags: tags,
              isGroupTask: _isGroupTask,
              estimatedDuration: _estimatedDuration,
              progress: _progress,
              attachmentPaths: _attachmentPaths,
            );
      } else {
        // Mode Tambah
        await ref.read(taskListProvider.notifier).addTask(
              title: _titleController.text,
              deadline: _selectedDeadline!,
              courseName: _courseController.text.isEmpty
                  ? null
                  : _courseController.text,
              priority: _selectedPriority,
              notes:
                  _notesController.text.isEmpty ? null : _notesController.text,
              repeatInterval: _selectedRepeat,
              tags: tags,
              isGroupTask: _isGroupTask,
              estimatedDuration: _estimatedDuration,
              progress: _progress,
              attachmentPaths: _attachmentPaths,
            );
      }

      if (mounted) {
        // Refresh list dan kembali
        ref.read(taskListProvider.notifier).refresh();
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditMode
                  ? 'Tugas berhasil diperbarui!'
                  : 'Tugas berhasil ditambahkan! 🎉',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menyimpan: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _importFromClipboard(BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    // Kita gunakan dialog untuk input JSON jika clipboard API ribet di beberapa env
    final jsonStr = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final controller = TextEditingController();
        return AlertDialog(
          title: const Text('Tempel Kode Tugas'),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: 'Tempel kode JSON di sini...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Batal')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, controller.text),
                child: const Text('Impor')),
          ],
        );
      },
    );

    if (jsonStr == null || jsonStr.isEmpty) return;

    try {
      final map = jsonDecode(jsonStr);
      if (map['type'] == 'TugasPintar_GroupTask') {
        setState(() {
          _titleController.text = map['title'] ?? '';
          _courseController.text = map['course'] ?? '';
          _notesController.text = map['notes'] ?? '';
          _tagsController.text = (map['tags'] as List?)?.join(', ') ?? '';
          _isGroupTask = true;
          if (map['deadline'] != null) {
            _selectedDeadline = DateTime.parse(map['deadline']).toLocal();
          }
          if (map['priority'] != null) {
            _selectedPriority = Priority.values[map['priority']];
          }
        });
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Tugas Kelompok berhasil diimpor!')),
        );
      } else {
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Format kode tidak dikenali')),
        );
      }
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text('Gagal membaca kode')),
      );
    }
  }
}
