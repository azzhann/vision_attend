import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.employeeId,
    required this.fullName,
    required this.email,
    required this.department,
    required this.role,
    this.hourlyRate = 10,
    this.overtimeRate = 15,
  });

  final String id;
  final String employeeId;
  final String fullName;
  final String email;
  final String department;
  final String role;
  final double hourlyRate;
  final double overtimeRate;

  bool get isAdmin => role.toLowerCase() == 'admin';

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    return AppUser(
      id: doc.id,
      employeeId: _cleanEmployeeId(data['employee_id']),
      fullName: _cleanUpperText(data['full_name'], fallback: 'UNKNOWN USER'),
      email: data['email']?.toString().trim().toLowerCase() ?? '',
      department: _cleanUpperText(data['department'], fallback: 'UNASSIGNED'),
      role: data['role']?.toString().toLowerCase() ?? 'employee',
      hourlyRate: _cleanRate(data['hourly_rate'], fallback: 10),
      overtimeRate: _cleanRate(data['overtime_rate'], fallback: 15),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'employee_id': employeeId,
      'full_name': fullName,
      'email': email,
      'department': department,
      'role': role,
    };
  }

  static String _cleanEmployeeId(dynamic value) {
    return (value?.toString() ?? '').trim().replaceAll(RegExp(r'\s+'), '').toUpperCase();
  }

  static String _cleanUpperText(dynamic value, {required String fallback}) {
    final text = (value?.toString() ?? '').trim();
    return text.isEmpty ? fallback : text.toUpperCase();
  }

  static double _cleanRate(dynamic value, {required double fallback}) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
