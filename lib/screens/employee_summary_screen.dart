import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_user.dart';
import '../models/attendance_record.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/metric_card.dart';
import '../widgets/screen_header.dart';
import '../widgets/status_chip.dart';

class EmployeeSummaryScreen extends StatelessWidget {
  const EmployeeSummaryScreen({
    required this.user,
    super.key,
  });

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AttendanceRecord>>(
      stream: AppServices.firestore.employeeAttendanceStream(user.employeeId),
      builder: (context, snapshot) {
        final records = snapshot.data ?? [];
        final completed = records.where((record) => record.isCompleted).length;
        final todayRecord = _latestTodayRecord(records);

        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
          children: [
            const ScreenHeader(
              title: 'Summary',
              subtitle: 'Personal report',
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    title: 'Total Records',
                    value: records.length.toString(),
                    icon: Icons.calendar_month_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricCard(
                    title: 'Completed',
                    value: completed.toString(),
                    icon: Icons.verified_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _TodayStatusCard(record: todayRecord),
            const SizedBox(height: 18),
            _WeeklyChart(records: records),
          ],
        );
      },
    );
  }

  static AttendanceRecord? _latestTodayRecord(List<AttendanceRecord> records) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final todayRecords = records.where((record) {
      final date = record.date ?? record.punchIn;
      if (date == null) {
        return false;
      }

      return DateTime(date.year, date.month, date.day) == today;
    }).toList()
      ..sort((a, b) {
        final aDate = a.punchIn ?? a.date ?? DateTime(1970);
        final bDate = b.punchIn ?? b.date ?? DateTime(1970);
        return bDate.compareTo(aDate);
      });

    return todayRecords.isEmpty ? null : todayRecords.first;
  }
}

class _TodayStatusCard extends StatelessWidget {
  const _TodayStatusCard({required this.record});

  final AttendanceRecord? record;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final status = _statusLabel(record);

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.rose.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(_statusIcon(status), color: AppColors.rose),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Today Status',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _statusDescription(status),
                      style: TextStyle(
                        color: color.withOpacity(0.58),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              StatusChip(status: status),
            ],
          ),
          if (record != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _MiniTime(
                    label: 'Punch In',
                    value: _formatTime(record!.punchIn, record!.punchInLabel),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniTime(
                    label: 'Punch Out',
                    value: _formatTime(record!.punchOut, record!.punchOutLabel),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _statusLabel(AttendanceRecord? record) {
    if (record == null) {
      return 'No Record';
    }

    if (record.isCompleted) {
      return 'Completed';
    }

    if (record.isPunchedIn) {
      return 'Punched In';
    }

    return record.status.isEmpty ? 'No Record' : record.status;
  }

  static String _statusDescription(String status) {
    final normalized = status.toLowerCase();
    if (normalized == 'completed') {
      return 'Punch in and punch out recorded.';
    }

    if (normalized == 'punched in') {
      return 'You are currently checked in.';
    }

    return 'No attendance record for today yet.';
  }

  static IconData _statusIcon(String status) {
    final normalized = status.toLowerCase();
    if (normalized == 'completed') {
      return Icons.verified_rounded;
    }

    if (normalized == 'punched in') {
      return Icons.login_rounded;
    }

    return Icons.event_busy_rounded;
  }

  static String _formatTime(DateTime? value, String fallback) {
    if (value == null) {
      return fallback.isEmpty ? '--' : fallback;
    }

    return DateFormat('hh:mm a').format(value);
  }
}

class _MiniTime extends StatelessWidget {
  const _MiniTime({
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
        color: AppColors.maroonSoft.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.maroon.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color.withOpacity(0.56),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.records});

  final List<AttendanceRecord> records;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    final days = List.generate(7, (index) {
      final day = DateTime.now().subtract(Duration(days: 6 - index));
      final count = records.where((record) {
        final date = record.date ?? record.punchIn;
        if (date == null) {
          return false;
        }

        return date.year == day.year && date.month == day.month && date.day == day.day;
      }).length;

      return _DayCount(day: day, count: count);
    });
    final maxCount = days.fold<int>(1, (max, day) => day.count > max ? day.count : max);

    return GlassCard(
      padding: const EdgeInsets.all(20),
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
          const SizedBox(height: 6),
          Text(
            'Simple attendance activity view',
            style: TextStyle(
              color: color.withOpacity(0.58),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 148,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((day) {
                final height = 30 + (day.count / maxCount) * 88;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 360),
                          height: height,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [AppColors.rose, AppColors.maroon],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          DateFormat('E').format(day.day),
                          style: TextStyle(
                            color: color.withOpacity(0.56),
                            fontSize: 12,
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

class _DayCount {
  const _DayCount({
    required this.day,
    required this.count,
  });

  final DateTime day;
  final int count;
}
