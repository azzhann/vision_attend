import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_user.dart';
import '../models/attendance_record.dart';
import '../models/salary_record.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/screen_header.dart';

class EmployeeSalaryScreen extends StatelessWidget {
  const EmployeeSalaryScreen({
    required this.user,
    super.key,
  });

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AttendanceRecord>>(
      stream: AppServices.firestore.employeeAttendanceStream(user.employeeId),
      builder: (context, snapshot) {
        final records = _thisMonth(snapshot.data ?? []);
        final salaryRecords = SalaryRecord.fromAttendance(
          records: records,
          hourlyRate: user.hourlyRate,
          overtimeRate: user.overtimeRate,
        ).where((record) => record.totalWorkingHours > 0).toList();
        final totals = SalaryTotals.fromRecords(salaryRecords);

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          children: [
            const ScreenHeader(
              title: 'Salary Information',
              subtitle: 'Estimated monthly pay',
            ),
            const SizedBox(height: 18),
            _TotalSalaryCard(totals: totals),
            const SizedBox(height: 14),
            _PayBreakdown(totals: totals, user: user),
            const SizedBox(height: 16),
            Text(
              'Daily Records',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
            ),
            const SizedBox(height: 10),
            if (salaryRecords.isEmpty)
              const GlassCard(
                child: Text(
                  'No completed attendance records for this month yet.',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              )
            else
              ...salaryRecords.map((record) => _SalaryTile(record: record)),
          ],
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

class _TotalSalaryCard extends StatelessWidget {
  const _TotalSalaryCard({required this.totals});

  final SalaryTotals totals;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Salary (Est.)',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _money(totals.totalSalary),
            style: const TextStyle(
              color: AppColors.maroonSoft,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Final salary may vary based on company policy.',
            style: TextStyle(
              color: AppColors.maroonSoft,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _PayBreakdown extends StatelessWidget {
  const _PayBreakdown({
    required this.totals,
    required this.user,
  });

  final SalaryTotals totals;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          _InfoLine(label: 'Basic Salary', value: _money(totals.dailySalary)),
          _InfoLine(label: 'Overtime Pay', value: _money(totals.overtimePay)),
          _InfoLine(label: 'Total Working Hours', value: _formatHours(totals.totalWorkingHours)),
          _InfoLine(label: 'Overtime Hours', value: _formatHours(totals.overtimeHours)),
          _InfoLine(label: 'Hourly Rate', value: '${_money(user.hourlyRate)} / hour'),
          _InfoLine(label: 'Overtime Rate', value: '${_money(user.overtimeRate)} / hour'),
        ],
      ),
    );
  }
}

class _SalaryTile extends StatelessWidget {
  const _SalaryTile({required this.record});

  final SalaryRecord record;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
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
            child: const Icon(Icons.payments_rounded, color: AppColors.maroonSoft),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date == null ? 'No date' : DateFormat('dd MMM yyyy').format(date),
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${_formatHours(record.totalWorkingHours)} - OT ${_formatHours(record.overtimeHours)}',
                  style: TextStyle(
                    color: color.withOpacity(0.58),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${_time(record.attendance.punchIn, record.attendance.punchInLabel)} - ${_time(record.attendance.punchOut, record.attendance.punchOutLabel)}',
                  style: TextStyle(
                    color: color.withOpacity(0.48),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            _money(record.totalSalary),
            style: const TextStyle(
              color: AppColors.maroonSoft,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: color.withOpacity(0.62),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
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

String _time(DateTime? value, String fallback) {
  if (value == null) {
    return fallback.isEmpty ? '--:--' : fallback;
  }

  return DateFormat('hh:mm a').format(value);
}

String _formatHours(double hours) {
  final wholeHours = hours.floor();
  final minutes = ((hours - wholeHours) * 60).round();
  return '${wholeHours}h ${minutes.toString().padLeft(2, '0')}m';
}
