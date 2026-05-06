import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/attendance_record.dart';
import 'app_environment.dart';

class FirestoreService {
  FirestoreService();

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  Stream<AppUser> userById({
    required String uid,
    required String email,
  }) {
    if (!AppEnvironment.firebaseReady) {
      return Stream.value(_demoUserForEmail(email));
    }

    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return AppUser.fromDoc(doc);
      }

      return AppUser(
        id: uid,
        employeeId: 'UNKNOWN',
        fullName: email.split('@').first,
        email: email,
        department: 'Unassigned',
        role: 'employee',
      );
    });
  }

  Stream<AppUser> userByEmail(String email) {
    if (!AppEnvironment.firebaseReady) {
      return Stream.value(_demoUserForEmail(email));
    }

    return _firestore
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return AppUser(
          id: email,
          employeeId: 'UNKNOWN',
          fullName: email.split('@').first,
          email: email,
          department: 'Unassigned',
          role: 'employee',
        );
      }

      return AppUser.fromDoc(snapshot.docs.first);
    });
  }

  Stream<List<AppUser>> usersStream() {
    if (!AppEnvironment.firebaseReady) {
      return Stream.value(_demoUsers);
    }

    return _firestore.collection('users').snapshots().map((snapshot) {
      final users = snapshot.docs.map(AppUser.fromDoc).toList();
      users.sort((a, b) => a.fullName.compareTo(b.fullName));
      return users;
    });
  }

  Stream<List<AttendanceRecord>> employeeAttendanceStream(String employeeId) {
    if (!AppEnvironment.firebaseReady) {
      return Stream.value(
        _demoAttendance
            .where((record) => record.employeeId == employeeId)
            .toList()
          ..sort(_sortRecords),
      );
    }

    return _firestore
        .collection('attendance')
        .where('employee_id', isEqualTo: employeeId)
        .snapshots()
        .map((snapshot) {
      final records = snapshot.docs.map(AttendanceRecord.fromDoc).toList();
      records.sort(_sortRecords);
      return records;
    });
  }

  Stream<AttendanceRecord?> todayAttendanceStream(String employeeId) {
    return employeeAttendanceStream(employeeId).map((records) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      for (final record in records) {
        final date = record.date ?? record.punchIn;
        if (date == null) {
          continue;
        }

        if (DateTime(date.year, date.month, date.day) == today) {
          return record;
        }
      }

      return null;
    });
  }

  Stream<List<AttendanceRecord>> allAttendanceStream() {
    if (!AppEnvironment.firebaseReady) {
      return Stream.value(_demoAttendance..sort(_sortRecords));
    }

    return _firestore.collection('attendance').snapshots().map((snapshot) {
      final records = snapshot.docs.map(AttendanceRecord.fromDoc).toList();
      records.sort(_sortRecords);
      return records;
    });
  }

  AppUser _demoUserForEmail(String email) {
    return _demoUsers.firstWhere(
      (user) => user.email.toLowerCase() == email.toLowerCase(),
      orElse: () => _demoUsers.first,
    );
  }

  static int _sortRecords(AttendanceRecord a, AttendanceRecord b) {
    final aDate = a.date ?? a.punchIn ?? DateTime(1970);
    final bDate = b.date ?? b.punchIn ?? DateTime(1970);
    return bDate.compareTo(aDate);
  }
}

final List<AppUser> _demoUsers = [
  const AppUser(
    id: 'demo-employee',
    employeeId: 'EMP-1001',
    fullName: 'Mir',
    email: 'mir@visionattend.com',
    department: 'Operations',
    role: 'employee',
  ),
  const AppUser(
    id: 'demo-admin',
    employeeId: 'ADM-9001',
    fullName: 'Admin Mir',
    email: 'admin@visionattend.com',
    department: 'Management',
    role: 'admin',
  ),
  const AppUser(
    id: 'demo-2',
    employeeId: 'EMP-1002',
    fullName: 'Aina Rahman',
    email: 'aina@visionattend.com',
    department: 'Finance',
    role: 'employee',
  ),
  const AppUser(
    id: 'demo-3',
    employeeId: 'EMP-1003',
    fullName: 'Farid Khan',
    email: 'farid@visionattend.com',
    department: 'Engineering',
    role: 'employee',
  ),
];

final DateTime _now = DateTime.now();
final DateTime _today = DateTime(_now.year, _now.month, _now.day);

final List<AttendanceRecord> _demoAttendance = [
  AttendanceRecord(
    id: 'att-1',
    employeeId: 'EMP-1001',
    name: 'Mir',
    email: 'mir@visionattend.com',
    date: _today,
    punchIn: _today.add(const Duration(hours: 8, minutes: 48)),
    punchOut: null,
    status: 'Punched In',
  ),
  AttendanceRecord(
    id: 'att-2',
    employeeId: 'EMP-1001',
    name: 'Mir',
    email: 'mir@visionattend.com',
    date: _today.subtract(const Duration(days: 1)),
    punchIn: _today.subtract(const Duration(days: 1)).add(const Duration(hours: 8, minutes: 55)),
    punchOut: _today.subtract(const Duration(days: 1)).add(const Duration(hours: 17, minutes: 41)),
    status: 'Completed',
  ),
  AttendanceRecord(
    id: 'att-3',
    employeeId: 'EMP-1001',
    name: 'Mir',
    email: 'mir@visionattend.com',
    date: _today.subtract(const Duration(days: 2)),
    punchIn: _today.subtract(const Duration(days: 2)).add(const Duration(hours: 9, minutes: 12)),
    punchOut: _today.subtract(const Duration(days: 2)).add(const Duration(hours: 18, minutes: 3)),
    status: 'Completed',
  ),
  AttendanceRecord(
    id: 'att-4',
    employeeId: 'EMP-1002',
    name: 'Aina Rahman',
    email: 'aina@visionattend.com',
    date: _today,
    punchIn: _today.add(const Duration(hours: 8, minutes: 39)),
    punchOut: _today.add(const Duration(hours: 17, minutes: 34)),
    status: 'Completed',
  ),
  AttendanceRecord(
    id: 'att-5',
    employeeId: 'EMP-1003',
    name: 'Farid Khan',
    email: 'farid@visionattend.com',
    date: _today,
    punchIn: _today.add(const Duration(hours: 9, minutes: 7)),
    punchOut: null,
    status: 'Punched In',
  ),
];
