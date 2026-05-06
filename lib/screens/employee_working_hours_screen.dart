import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_user.dart';
import '../models/attendance_record.dart';
import '../models/salary_record.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/screen_header.dart';

class EmployeeWorkingHoursScreen extends StatelessWidget {
  const EmployeeWorkingHoursScreen({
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
        );
        final totals = SalaryTotals.fromRecords(salaryRecords);

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
          children: [
            const ScreenHeader(
              title: 'Working Hours',
              subtitle: 'Monthly overview',
            ),
            const SizedBox(height: 18),
            _HeroHoursCard(totals: totals),
            const SizedBox(height: 14),
            _HoursBreakdown(totals: totals),
            const SizedBox(height: 16),
            _HoursChart(records: salaryRecords),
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

class _HeroHoursCard extends StatelessWidget {
  const _HeroHoursCard({required this.totals});

  final SalaryTotals totals;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      radius: 24,
      child: Column(
        children: [
          Text(
            _formatHours(totals.totalWorkingHours),
            style: const TextStyle(
              color: AppColors.maroonSoft,
              fontSize: 34,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Total Working Hours',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
          ),
        ],
      ),
    );
  }
}

class _HoursBreakdown extends StatelessWidget {
  const _HoursBreakdown({required this.totals});

  final SalaryTotals totals;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          _InfoLine(label: 'Working Days', value: '${totals.workingDays} Days'),
          _InfoLine(label: 'Average / Day', value: _formatHours(totals.averageHours)),
          _InfoLine(label: 'Normal Hours', value: _formatHours(totals.normalHours)),
          _InfoLine(label: 'Overtime', value: _formatHours(totals.overtimeHours)),
        ],
      ),
    );
  }
}

class _HoursChart extends StatelessWidget {
  const _HoursChart({required this.records});

  final List<SalaryRecord> records;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final days = List.generate(7, (index) {
      final day = DateTime.now().subtract(Duration(days: 6 - index));
      final hours = records.where((record) {
        final date = record.date;
        return date != null && date.year == day.year && date.month == day.month && date.day == day.day;
      }).fold<double>(0, (total, record) => total + record.totalWorkingHours);

      return _DayHours(day: day, hours: hours);
    });
    final maxHours = days.fold<double>(1, (max, day) => day.hours > max ? day.hours : max);

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Last 7 Days',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 18,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 148,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((day) {
                final height = 18 + (day.hours / maxHours) * 92;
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
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: day.hours > 8
                                  ? const [AppColors.maroonSoft, AppColors.maroon]
                                  : const [AppColors.rose, AppColors.maroonSoft],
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

class _DayHours {
  const _DayHours({
    required this.day,
    required this.hours,
  });

  final DateTime day;
  final double hours;
}

String _formatHours(double hours) {
  final wholeHours = hours.floor();
  final minutes = ((hours - wholeHours) * 60).round();
  return '${wholeHours}h ${minutes.toString().padLeft(2, '0')}m';
}
