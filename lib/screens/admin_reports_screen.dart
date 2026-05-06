import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_user.dart';
import '../models/attendance_record.dart';
import '../models/attendance_summary.dart';
import '../models/salary_record.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/screen_header.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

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
            final records = attendanceSnapshot.data ?? [];
            final summary = AttendanceSummary.fromRecords(
              totalEmployees: users.length,
              records: records,
            );
            final salaryRecords = records.map((record) {
              final user = usersByEmployeeId[record.employeeId];
              return SalaryRecord(
                attendance: record,
                hourlyRate: user?.hourlyRate ?? 10,
                overtimeRate: user?.overtimeRate ?? 15,
              );
            }).where((record) => record.totalWorkingHours > 0).toList();
            final totals = SalaryTotals.fromRecords(salaryRecords);

            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
              children: [
                const ScreenHeader(
                  title: 'Reports & Analytics',
                  subtitle: 'Attendance and payroll trend',
                ),
                const SizedBox(height: 18),
                _OverviewCard(summary: summary),
                const SizedBox(height: 14),
                _PayrollOverview(totals: totals),
                const SizedBox(height: 16),
                _TrendChart(records: records),
              ],
            );
          },
        );
      },
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.summary});

  final AttendanceSummary summary;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Attendance Overview',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ReportMetric(
                  label: 'Present Today',
                  value: summary.attendanceToday.toString(),
                  color: AppColors.maroonSoft,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ReportMetric(
                  label: 'Completed',
                  value: summary.completedToday.toString(),
                  color: AppColors.maroonSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _ReportMetric(
                  label: 'Punched In',
                  value: summary.punchedInToday.toString(),
                  color: AppColors.rose,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ReportMetric(
                  label: 'Employees',
                  value: summary.totalEmployees.toString(),
                  color: AppColors.maroon,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PayrollOverview extends StatelessWidget {
  const _PayrollOverview({required this.totals});

  final SalaryTotals totals;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.maroonSoft.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.trending_up_rounded, color: AppColors.maroonSoft),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Payroll Estimate',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_money(totals.totalSalary)} - ${_formatHours(totals.totalWorkingHours)} worked',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.58),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.records});

  final List<AttendanceRecord> records;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final days = List.generate(7, (index) {
      final day = DateTime.now().subtract(Duration(days: 6 - index));
      final count = records.where((record) {
        final date = record.date ?? record.punchIn;
        return date != null && date.year == day.year && date.month == day.month && date.day == day.day;
      }).length;
      return _DayCount(day: day, count: count);
    });
    final maxCount = days.fold<int>(1, (max, day) => day.count > max ? day.count : max);

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Attendance Trend',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((day) {
                final height = 22 + (day.count / maxCount) * 92;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          height: height,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [AppColors.rose, AppColors.maroonSoft],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DateFormat('E').format(day.day),
                          style: TextStyle(
                            color: color.withOpacity(0.58),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportMetric extends StatelessWidget {
  const _ReportMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.58),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayCount {
  const _DayCount({
    required this.day,
    required this.count,
  });

  final DateTime day;
  final int count;
}

String _money(double value) {
  return 'RM ${value.toStringAsFixed(2)}';
}

String _formatHours(double hours) {
  final wholeHours = hours.floor();
  final minutes = ((hours - wholeHours) * 60).round();
  return '${wholeHours}h ${minutes.toString().padLeft(2, '0')}m';
}
