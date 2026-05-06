import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_user.dart';
import '../models/attendance_record.dart';
import '../models/salary_record.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/screen_header.dart';

class AdminSalaryScreen extends StatelessWidget {
  const AdminSalaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AppUser>>(
      stream: AppServices.firestore.usersStream(),
      builder: (context, usersSnapshot) {
        final users = usersSnapshot.data ?? [];
        final usersByEmployeeId = {
          for (final user in users) user.employeeId: user,
        };

        return StreamBuilder<List<AttendanceRecord>>(
          stream: AppServices.firestore.allAttendanceStream(),
          builder: (context, attendanceSnapshot) {
            final records = _thisMonth(attendanceSnapshot.data ?? []);
            final salaryRecords = records.map((record) {
              final user = usersByEmployeeId[record.employeeId];
              return SalaryRecord(
                attendance: record,
                hourlyRate: user?.hourlyRate ?? 10,
                overtimeRate: user?.overtimeRate ?? 15,
              );
            }).where((record) => record.totalWorkingHours > 0).toList();
            final totals = SalaryTotals.fromRecords(salaryRecords);
            final paidEmployees = salaryRecords.map((record) => record.attendance.employeeId).toSet().length;
            final completed = salaryRecords.where((record) => record.isCompleted).length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
              children: [
                const ScreenHeader(
                  title: 'Salary Management',
                  subtitle: 'Working hours based payroll',
                ),
                const SizedBox(height: 18),
                _PayrollCard(
                  totalPayroll: totals.totalSalary,
                  paidEmployees: paidEmployees,
                  pendingRecords: salaryRecords.length - completed,
                ),
                const SizedBox(height: 16),
                if (salaryRecords.isEmpty)
                  const GlassCard(
                    child: Text(
                      'No attendance data available for salary calculation.',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  )
                else
                  ...salaryRecords.map((record) => _AdminSalaryTile(record: record)),
              ],
            );
          },
        );
      },
    );
  }

  static List<AttendanceRecord> _thisMonth(List<AttendanceRecord> records) {
    final now = DateTime.now();
    return records.where((record) {
      final date = record.date ?? record.punchIn;
      return date != null && date.year == now.year && date.month == now.month;
    }).toList();
  }
}

class _PayrollCard extends StatelessWidget {
  const _PayrollCard({
    required this.totalPayroll,
    required this.paidEmployees,
    required this.pendingRecords,
  });

  final double totalPayroll;
  final int paidEmployees;
  final int pendingRecords;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Payroll (Est.)',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _money(totalPayroll),
            style: const TextStyle(
              color: AppColors.maroonSoft,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _MiniMetric(label: 'Employees', value: paidEmployees.toString()),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniMetric(label: 'Pending', value: pendingRecords.toString()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminSalaryTile extends StatelessWidget {
  const _AdminSalaryTile({required this.record});

  final SalaryRecord record;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final attendance = record.attendance;
    final date = record.date;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.maroonSoft.withOpacity(0.12),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.receipt_long_rounded, color: AppColors.maroonSoft),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attendance.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${attendance.employeeId} - ${date == null ? 'No date' : DateFormat('dd MMM yyyy').format(date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color.withOpacity(0.58),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_formatHours(record.totalWorkingHours)} working - OT ${_formatHours(record.overtimeHours)}',
                  style: TextStyle(
                    color: color.withOpacity(0.48),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _money(record.totalSalary),
                style: const TextStyle(
                  color: AppColors.maroonSoft,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                record.isCompleted ? 'Completed' : 'Estimating',
                style: TextStyle(
                  color: record.isCompleted ? AppColors.maroonSoft : AppColors.rose,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  const _MiniMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceAlt.withOpacity(0.72),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.58),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

String _money(double value) {
  return 'RM ${value.toStringAsFixed(2)}';
}

String _formatHours(double hours) {
  final wholeHours = hours.floor();
  final minutes = ((hours - wholeHours) * 60).round();
  return '${wholeHours}h ${minutes.toString().padLeft(2, '0')}m';
}
