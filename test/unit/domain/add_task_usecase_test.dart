import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:tugaspintar/domain/entities/task.dart';
import 'package:tugaspintar/domain/repositories/task_repository.dart';
import 'package:tugaspintar/domain/usecases/task/add_task_usecase.dart';
import 'package:tugaspintar/services/notification_service.dart';

// =====================================================================
// MOCK CLASSES
// =====================================================================

class MockTaskRepository extends Mock implements TaskRepository {}

class MockNotificationService extends Mock implements NotificationService {}

void main() {
  late AddTaskUseCase useCase;
  late MockTaskRepository mockRepo;
  late MockNotificationService mockNotifService;

  setUpAll(() {
    // Register fallback values untuk mocktail
    registerFallbackValue(
      Task(
        id: 'fallback',
        title: 'Fallback',
        deadline: DateTime.now().add(const Duration(days: 1)).toUtc(),
        createdAt: DateTime.now().toUtc(),
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  });

  setUp(() {
    mockRepo = MockTaskRepository();
    mockNotifService = MockNotificationService();

    useCase = AddTaskUseCase(
      repository: mockRepo,
      notificationService: mockNotifService,
    );

    // Default mock behavior
    when(() => mockRepo.addTask(any())).thenAnswer((_) async {});
    when(
      () => mockNotifService.scheduleTaskNotifications(any()),
    ).thenAnswer((_) async {});
    when(() => mockNotifService.updateSettings(any())).thenReturn(null);
  });

  group('AddTaskUseCase', () {
    test('berhasil tambah task dengan input valid', () async {
      final deadline = DateTime.now().add(const Duration(days: 2)).toLocal();

      final task = await useCase.execute(
        title: 'Laporan Praktikum',
        deadline: deadline,
        courseName: 'Kimia Organik',
        priority: Priority.high,
      );

      // Verifikasi
      expect(task.title, 'Laporan Praktikum');
      expect(task.courseName, 'Kimia Organik');
      expect(task.priority, Priority.high);
      expect(task.status, TaskStatus.active);
      expect(task.id, isNotEmpty);

      // Pastikan repo.addTask dipanggil
      verify(() => mockRepo.addTask(any())).called(1);

      // Pastikan notifikasi dijadwalkan
      verify(() => mockNotifService.scheduleTaskNotifications(any())).called(1);
    });

    test('throw ArgumentError jika judul kosong', () async {
      expect(
        () => useCase.execute(
          title: '   ', // Hanya spasi
          deadline: DateTime.now().add(const Duration(days: 1)),
        ),
        throwsA(isA<ArgumentError>()),
      );

      // Pastikan repo TIDAK dipanggil
      verifyNever(() => mockRepo.addTask(any()));
    });

    test('throw ArgumentError jika deadline kurang dari 30 menit', () async {
      expect(
        () => useCase.execute(
          title: 'Task Valid',
          deadline: DateTime.now().add(
            const Duration(minutes: 10),
          ), // < 30 menit
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('judul di-trim dengan benar', () async {
      final deadline = DateTime.now().add(const Duration(days: 1));

      final task = await useCase.execute(
        title: '  Laporan  ', // Ada spasi di awal/akhir
        deadline: deadline,
      );

      expect(task.title, 'Laporan'); // Sudah di-trim
    });

    test('courseName kosong di-ubah ke null', () async {
      final task = await useCase.execute(
        title: 'Test',
        deadline: DateTime.now().add(const Duration(hours: 2)),
        courseName: '   ', // Spasi saja → null
      );

      expect(task.courseName, isNull);
    });

    test('notif gagal tidak mencegah task tersimpan', () async {
      // Mock notif lempar error
      when(
        () => mockNotifService.scheduleTaskNotifications(any()),
      ).thenThrow(Exception('Notif error'));

      // Task tetap harus tersimpan
      final task = await useCase.execute(
        title: 'Task Tetap Tersimpan',
        deadline: DateTime.now().add(const Duration(hours: 2)),
      );

      expect(task.title, 'Task Tetap Tersimpan');
      verify(() => mockRepo.addTask(any())).called(1);
    });
  });
}
