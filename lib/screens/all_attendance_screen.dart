import 'package:flutter/material.dart';

import '../models/attendance_record.dart';
import '../services/app_services.dart';
import '../widgets/attendance_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/screen_header.dart';

class AllAttendanceScreen extends StatefulWidget {
  const AllAttendanceScreen({super.key});

  @override
  State<AllAttendanceScreen> createState() => _AllAttendanceScreenState();
}

class _AllAttendanceScreenState extends State<AllAttendanceScreen> {
  String _query = '';
  String _status = 'All';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AttendanceRecord>>(
      stream: AppServices.firestore.allAttendanceStream(),
      builder: (context, snapshot) {
        final records = _filter(snapshot.data ?? []);

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
          itemCount: records.isEmpty ? 3 : records.length + 2,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return const ScreenHeader(
                title: 'All Attendance',
                subtitle: 'Admin control',
              );
            }

            if (index == 1) {
              return GlassCard(
                child: Column(
                  children: [
                    TextField(
                      onChanged: (value) => setState(() => _query = value),
                      decoration: const InputDecoration(
                        hintText: 'Search name, email or employee ID',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _status,
                      items: const [
                        DropdownMenuItem(value: 'All', child: Text('All statuses')),
                        DropdownMenuItem(value: 'Punched In', child: Text('Punched In')),
                        DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _status = value);
                        }
                      },
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.tune_rounded),
                        labelText: 'Status filter',
                      ),
                    ),
                  ],
                ),
              );
            }

            if (records.isEmpty) {
              return const EmptyState(
                title: 'No matching records',
                message: 'Try another search or status filter.',
                icon: Icons.manage_search_rounded,
              );
            }

            return AttendanceTile(record: records[index - 2], showEmployee: true);
          },
        );
      },
    );
  }

  List<AttendanceRecord> _filter(List<AttendanceRecord> records) {
    final query = _query.trim().toLowerCase();

    return records.where((record) {
      final matchesStatus = _status == 'All' ||
          (_status == 'Completed' && record.isCompleted) ||
          (_status == 'Punched In' && record.isPunchedIn);
      final matchesQuery = query.isEmpty ||
          record.name.toLowerCase().contains(query) ||
          record.email.toLowerCase().contains(query) ||
          record.employeeId.toLowerCase().contains(query);

      return matchesStatus && matchesQuery;
    }).toList();
  }
}
