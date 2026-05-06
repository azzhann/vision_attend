import 'attendance_record.dart';

class AttendanceSummary {
  const AttendanceSummary({
    required this.totalEmployees,
    required this.attendanceToday,
    required this.completedToday,
    required this.punchedInToday,
  });

  final int totalEmployees;
  final int attendanceToday;
  final int completedToday;
  final int punchedInToday;

  factory AttendanceSummary.fromRecords({
    required int totalEmployees,
    required List<AttendanceRecord> records,
  }) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayRecords = records.where((record) {
      final date = record.date ?? record.punchIn;
      if (date == null) {
        return false;
      }

      return DateTime(date.year, date.month, date.day) == today;
    }).toList();

    return AttendanceSummary(
      totalEmployees: totalEmployees,
      attendanceToday: todayRecords.length,
      completedToday: todayRecords.where((record) => record.isCompleted).length,
      punchedInToday: todayRecords.where((record) => record.isPunchedIn).length,
    );
  }
}
