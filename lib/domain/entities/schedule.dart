/// Entity Jadwal Kuliah.
class Schedule {
  final String id;
  final String courseName;
  final int dayOfWeek; // 1 = Senin, 7 = Minggu
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final int? colorHex;

  const Schedule({
    required this.id,
    required this.courseName,
    required this.dayOfWeek,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    this.colorHex,
  });

  String get dayName {
    switch (dayOfWeek) {
      case 1:
        return 'Senin';
      case 2:
        return 'Selasa';
      case 3:
        return 'Rabu';
      case 4:
        return 'Kamis';
      case 5:
        return 'Jumat';
      case 6:
        return 'Sabtu';
      case 7:
        return 'Minggu';
      default:
        return '';
    }
  }

  String get timeRange =>
      '${startHour.toString().padLeft(2, '0')}:${startMinute.toString().padLeft(2, '0')} - '
      '${endHour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';
}
