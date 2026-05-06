import 'attendance_record.dart';

class SalaryRecord {
  const SalaryRecord({
    required this.attendance,
    required this.hourlyRate,
    required this.overtimeRate,
    this.standardHours = 8,
  });

  final AttendanceRecord attendance;
  final double hourlyRate;
  final double overtimeRate;
  final double standardHours;

  DateTime? get date => attendance.date ?? attendance.punchIn;
  bool get hasPunchIn => attendance.punchIn != null;
  bool get hasPunchOut => attendance.punchOut != null;
  bool get isCompleted => attendance.isCompleted && hasPunchIn && hasPunchOut;

  double get totalWorkingHours {
    final punchIn = attendance.punchIn;
    final punchOut = attendance.punchOut;

    if (punchIn == null) {
      return 0;
    }

    if (punchOut != null) {
      return _roundHours(punchOut.difference(punchIn));
    }

    if (attendance.isPunchedIn && _isToday(punchIn)) {
      return _roundHours(DateTime.now().difference(punchIn));
    }

    return 0;
  }

  double get normalHours {
    final total = totalWorkingHours;
    if (total <= 0) {
      return 0;
    }

    return total > standardHours ? standardHours : total;
  }

  double get overtimeHours {
    final overtime = totalWorkingHours - standardHours;
    return overtime > 0 ? overtime : 0;
  }

  double get dailySalary => normalHours * hourlyRate;
  double get overtimePay => overtimeHours * overtimeRate;
  double get totalSalary => dailySalary + overtimePay;

  static List<SalaryRecord> fromAttendance({
    required List<AttendanceRecord> records,
    required double hourlyRate,
    required double overtimeRate,
  }) {
    return records
        .map(
          (record) => SalaryRecord(
            attendance: record,
            hourlyRate: hourlyRate,
            overtimeRate: overtimeRate,
          ),
        )
        .toList();
  }

  static double _roundHours(Duration duration) {
    if (duration.isNegative) {
      return 0;
    }

    return double.parse((duration.inMinutes / 60).toStringAsFixed(2));
  }

  static bool _isToday(DateTime value) {
    final now = DateTime.now();
    return value.year == now.year && value.month == now.month && value.day == now.day;
  }
}

class SalaryTotals {
  const SalaryTotals({
    required this.totalWorkingHours,
    required this.normalHours,
    required this.overtimeHours,
    required this.dailySalary,
    required this.overtimePay,
    required this.totalSalary,
    required this.workingDays,
  });

  final double totalWorkingHours;
  final double normalHours;
  final double overtimeHours;
  final double dailySalary;
  final double overtimePay;
  final double totalSalary;
  final int workingDays;

  double get averageHours {
    if (workingDays == 0) {
      return 0;
    }

    return totalWorkingHours / workingDays;
  }

  factory SalaryTotals.fromRecords(List<SalaryRecord> records) {
    final salaryRecords = records.where((record) => record.totalWorkingHours > 0).toList();

    return SalaryTotals(
      totalWorkingHours: _sum(salaryRecords.map((record) => record.totalWorkingHours)),
      normalHours: _sum(salaryRecords.map((record) => record.normalHours)),
      overtimeHours: _sum(salaryRecords.map((record) => record.overtimeHours)),
      dailySalary: _sum(salaryRecords.map((record) => record.dailySalary)),
      overtimePay: _sum(salaryRecords.map((record) => record.overtimePay)),
      totalSalary: _sum(salaryRecords.map((record) => record.totalSalary)),
      workingDays: salaryRecords.length,
    );
  }

  static double _sum(Iterable<double> values) {
    return values.fold<double>(0, (total, value) => total + value);
  }
}
