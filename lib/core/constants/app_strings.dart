/// AppStrings — semua string literal UI TugasPintar.
/// Terpusat di sini untuk konsistensi & kemudahan lokalisasi.
abstract class AppStrings {
  // App
  static const String appName = 'NugasYuk!';

  // Navigation labels
  static const String navHome = 'Tugas';
  static const String navCalendar = 'Kalender';
  static const String navStats = 'Statistik';
  static const String navSettings = 'Pengaturan';

  // Home
  static const String filterAll = 'Semua';
  static const String filterActive = 'Aktif';
  static const String filterCompleted = 'Selesai';
  static const String filterOverdue = 'Overdue';

  // Empty states
  static const String emptyAll =
      'Belum ada tugas 🎉\nYuk tambah tugas pertamamu!';
  static const String emptyActive =
      'Semua tugas sudah beres!\nKerjamu keren banget 💪';
  static const String emptyCompleted =
      'Belum ada tugas yang diselesaikan.\nSemangat kerjain tugasnya!';
  static const String emptyOverdue =
      'Tidak ada deadline yang terlewat.\nPertahankan ya! 🌟';
  static const String emptyCalendarDay =
      'Hari ini tidak ada deadline.\nNikmati waktu luangmu 😊';

  // Notification permission banner
  static const String notifBannerTitle = 'Aktifkan Notifikasi';
  static const String notifBannerBody =
      'Aktifkan notifikasi supaya NugasYuk! bisa mengingatkan deadlinemu tepat waktu.';
  static const String notifBannerAction = 'Aktifkan Sekarang';

  // Add/Edit Task
  static const String addTaskTitle = 'Tambah Tugas';
  static const String editTaskTitle = 'Edit Tugas';
  static const String fieldTaskName = 'Judul Tugas *';
  static const String fieldTaskNameHint = 'Contoh: Laporan Praktikum Kimia';
  static const String fieldTaskNameError = 'Judul tugas tidak boleh kosong';
  static const String fieldCourse = 'Mata Kuliah';
  static const String fieldCourseHint = 'Contoh: Kimia Organik';
  static const String fieldDeadline = 'Deadline *';
  static const String fieldDeadlineHint = 'Pilih tanggal & jam';
  static const String fieldDeadlineError =
      'Deadline harus lebih dari 30 menit dari sekarang';
  static const String fieldPriority = 'Prioritas';
  static const String priorityLow = 'Rendah';
  static const String priorityMedium = 'Sedang';
  static const String priorityHigh = 'Tinggi';
  static const String fieldNotes = 'Catatan (opsional)';
  static const String fieldNotesHint =
      'Contoh: Kumpulkan via email dosen, max 5 halaman';
  static const String buttonSave = 'Simpan';
  static const String buttonCancel = 'Batal';

  // Task Detail
  static const String buttonComplete = 'Tandai Selesai';
  static const String buttonEdit = 'Edit';
  static const String buttonDelete = 'Hapus';
  static const String countdownDone = 'Selesai ✓';
  static const String countdownOverdue = 'Overdue!';
  static const String dialogDeleteTitle = 'Hapus Tugas?';
  static const String dialogDeleteBody =
      'Tugas ini akan dihapus permanen dan tidak bisa dikembalikan.';
  static const String dialogDeleteConfirm = 'Hapus';

  // Notifications (body text — diinterpolasi di NotificationService)
  static const String notifH3Title = '📅 3 Hari Lagi!';
  static const String notifH1Title = '⚠️ Besok Deadline!';
  static const String notifH0Title = '🔔 Hari ini Deadline!';
  static const String notifOverdueTitle = '😟 Deadline Terlewat';

  // Settings
  static const String settingsSection_notif = 'Pengaturan Notifikasi';
  static const String settingsNotifH3 = 'Ingatkan H-3';
  static const String settingsNotifH1 = 'Ingatkan H-1';
  static const String settingsNotifH0 = 'Ingatkan hari H';
  static const String settingsNotifOverdue = 'Ingatkan jika overdue';
  static const String settingsNotifTime = 'Jam notifikasi harian';
  static const String settingsSection_theme = 'Tampilan';
  static const String settingsTheme = 'Tema';
  static const String settingsThemeSystem = 'Ikuti sistem';
  static const String settingsThemeLight = 'Terang';
  static const String settingsThemeDark = 'Gelap';

  // Quick Add
  static const String quickAddTitle = 'Quick Add ⚡';
  static const String quickAddSubtitle = 'Ketik tugas + deadline langsung';
  static const String quickAddHint =
      'cth: Makalah Pancasila dikumpul Jumat 17.00';
  static const String quickAddSuccess = 'ditambahkan!';
  static const String quickAddAutoDetect = 'Auto-detect berhasil ✨';
  static const String quickAddPreview = 'Preview';
  static const String quickAddNoDeadline =
      'Deadline tidak terdeteksi — akan pilih manual';
}
