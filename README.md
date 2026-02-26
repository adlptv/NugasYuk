# TugasPintar 📚
> Aplikasi pengingat tugas mahasiswa — offline-first, reliabel, dan ringan.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)](https://flutter.dev)
[![Hive](https://img.shields.io/badge/Database-Hive-orange)](https://hivedb.dev)
[![Riverpod](https://img.shields.io/badge/State-Riverpod_2.x-green)](https://riverpod.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-brightgreen)](#)

## 📖 Tentang Aplikasi

**TugasPintar** membantu mahasiswa yang sering lupa deadline tugas karena:
- Notifikasi e-learning kampus tidak reliabel
- Tugas sering diumumkan secara lisan di kelas

**Solusi**: Aplikasi pengingat tugas mandiri yang bekerja 100% offline dengan notifikasi lokal yang reliable.

---

## ✨ Fitur Utama

| Fitur | Status |
|---|---|
| Tambah/Edit/Hapus tugas | ✅ MVP |
| Notifikasi H-3, H-1, H-0, Overdue | ✅ MVP |
| Filter: Semua/Aktif/Selesai/Overdue | ✅ MVP |
| Kalender tugas | ✅ MVP |
| Statistik pribadi | ✅ MVP |
| Dark mode | ✅ MVP |
| Offline-first (100%) | ✅ MVP |
| Cloud sync (Firebase) | 🔜 v2.0 |
| Foto attachment | 🔜 v1.1 |
| Home screen widget | 🔜 v1.1 |

---

## 🛠️ Tech Stack

- **Framework**: Flutter 3.x
- **State Management**: Riverpod 2.x
- **Database**: Hive (offline-first)
- **Routing**: GoRouter
- **Notifications**: flutter_local_notifications
- **Architecture**: Clean Architecture + MVVM

---

## 🚀 Cara Setup & Jalankan

### Prerequisites
- Flutter SDK ≥ 3.3.0
- Android Studio / VS Code
- Device/emulator Android 6.0+ (API 23+)

### Langkah Setup

```bash
# 1. Clone/download project
cd tugaspintar

# 2. Install dependencies
flutter pub get

# 3. Generate Hive adapters
flutter pub run build_runner build --delete-conflicting-outputs

# 4. Jalankan di mode debug
flutter run

# 5. Build APK release
flutter build apk --release --shrink
```

### Untuk Aktivasi Font Poppins (opsional)
Download font Poppins dari [Google Fonts](https://fonts.google.com/specimen/Poppins) dan taruh di `assets/fonts/`:
- `Poppins-Regular.ttf`
- `Poppins-Medium.ttf`
- `Poppins-SemiBold.ttf`
- `Poppins-Bold.ttf`

Atau hapus konfigurasi font di `pubspec.yaml` untuk menggunakan font sistem.

---

## 📁 Struktur Proyek

```
lib/
├── core/          # Constants, utils, extensions
├── domain/        # Entities, repositories (interface), use cases
├── data/          # Hive models, repository implementations
├── services/      # NotificationService, TimezoneService
├── presentation/  # Pages, widgets, notifiers, providers
└── routing/       # GoRouter setup
```

---

## 🧪 Menjalankan Test

```bash
# Unit tests
flutter test test/unit/

# Widget tests
flutter test test/widget/

# Semua tests
flutter test
```

---

## 📱 Build APK

```bash
# Debug APK (untuk development)
flutter build apk --debug

# Release APK (untuk distribusi)
flutter build apk --release --shrink

# APK tersimpan di: build/app/outputs/flutter-apk/app-release.apk
```

---

## 📋 Checklist Pra-Rilis

- [ ] `flutter analyze` 0 error
- [ ] Semua test passed
- [ ] Dark mode tested
- [ ] Notifikasi tested di device fisik
- [ ] APK size < 30MB
- [ ] Tested di Android 6, 10, 13

---

## 👥 Tim Pengembang

Proyek akademik — dibangun sebagai MVP untuk demonstrasi implementasi Flutter + Clean Architecture.

---

## 📄 Lisensi

MIT License — bebas digunakan untuk keperluan akademik.
