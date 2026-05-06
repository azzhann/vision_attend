import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.employeeId,
    required this.name,
    required this.email,
    required this.date,
    required this.punchIn,
    required this.punchOut,
    required this.status,
    this.dateLabel = '',
    this.punchInLabel = '',
    this.punchOutLabel = '',
  });

  final String id;
  final String employeeId;
  final String name;
  final String email;
  final DateTime? date;
  final DateTime? punchIn;
  final DateTime? punchOut;
  final String status;
  final String dateLabel;
  final String punchInLabel;
  final String punchOutLabel;

  bool get hasPunchIn => punchIn != null || _hasValue(punchInLabel);
  bool get hasPunchOut => punchOut != null || _hasValue(punchOutLabel);

  String get normalizedStatus => status.trim().toLowerCase().replaceAll('_', ' ');

  bool get isCompleted {
    return normalizedStatus == 'completed' ||
        normalizedStatus == 'complete' ||
        hasPunchOut;
  }

  bool get isPunchedIn {
    return !isCompleted &&
        (normalizedStatus == 'punched in' ||
            normalizedStatus == 'punch in' ||
            normalizedStatus == 'checked in' ||
            normalizedStatus == 'check in' ||
            normalizedStatus == 'active' ||
            hasPunchIn);
  }

  factory AttendanceRecord.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawDate = data['date'];
    final rawPunchIn = data['punch_in'];
    final rawPunchOut = data['punch_out'];
    final recordDate = _readDate(rawDate);
    final punchIn = _readDateTime(rawPunchIn, recordDate);
    final punchOut = _readDateTime(rawPunchOut, recordDate);
    final punchInLabel = _readLabel(rawPunchIn);
    final punchOutLabel = _readLabel(rawPunchOut);
    final rawStatus = data['status']?.toString().trim() ?? '';

    return AttendanceRecord(
      id: doc.id,
      employeeId: data['employee_id']?.toString() ?? '',
      name: data['name']?.toString() ?? 'Unknown',
      email: data['email']?.toString() ?? '',
      date: recordDate,
      punchIn: punchIn,
      punchOut: punchOut,
      status: rawStatus.isNotEmpty
          ? rawStatus
          : punchOut != null || _hasValue(punchOutLabel)
              ? 'Completed'
              : punchIn != null || _hasValue(punchInLabel)
                  ? 'Punched In'
                  : 'No Record',
      dateLabel: _readLabel(rawDate),
      punchInLabel: punchInLabel,
      punchOutLabel: punchOutLabel,
    );
  }

  static DateTime? _readDate(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    final text = value.toString().trim();
    if (text.isEmpty) {
      return null;
    }

    final parsed = DateTime.tryParse(text);
    if (parsed != null) {
      return parsed;
    }

    const formats = [
      'dd/MM/yyyy',
      'd/M/yyyy',
      'dd-MM-yyyy',
      'd-M-yyyy',
      'yyyy/MM/dd',
      'yyyy-MM-dd',
    ];

    for (final format in formats) {
      try {
        return DateFormat(format).parseStrict(text);
      } catch (_) {
        continue;
      }
    }

    return null;
  }

  static DateTime? _readDateTime(dynamic value, DateTime? baseDate) {
    final parsed = _readDate(value);
    if (parsed != null) {
      return parsed;
    }

    final text = value?.toString().trim() ?? '';
    if (!_hasValue(text)) {
      return null;
    }

    const formats = [
      'hh:mm a',
      'h:mm a',
      'HH:mm',
      'H:mm',
      'HH:mm:ss',
    ];

    for (final format in formats) {
      try {
        final time = DateFormat(format).parseStrict(text.toUpperCase());
        final date = baseDate ?? DateTime.now();
        return DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
          time.second,
        );
      } catch (_) {
        continue;
      }
    }

    return null;
  }

  static String _readLabel(dynamic value) {
    if (value == null || value is Timestamp || value is DateTime) {
      return '';
    }

    return value.toString();
  }

  static bool _hasValue(String value) {
    final text = value.trim().toLowerCase();
    return text.isNotEmpty && text != '--' && text != '-' && text != 'null';
  }
}
