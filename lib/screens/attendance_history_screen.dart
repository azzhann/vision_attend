import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/app_services.dart';
import '../widgets/attendance_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/screen_header.dart';

class AttendanceHistoryScreen extends StatelessWidget {
  const AttendanceHistoryScreen({
    required this.user,
    super.key,
  });

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AppServices.firestore.employeeAttendanceStream(user.employeeId),
      builder: (context, snapshot) {
        final records = snapshot.data ?? [];

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
          itemCount: records.isEmpty ? 2 : records.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return const ScreenHeader(
                title: 'Attendance History',
                subtitle: 'Your own records',
              );
            }

            if (records.isEmpty) {
              return const EmptyState(
                title: 'No records found',
                message: 'Attendance records from Firestore will appear here.',
                icon: Icons.history_rounded,
              );
            }

            return AttendanceTile(record: records[index - 1]);
          },
        );
      },
    );
  }
}
