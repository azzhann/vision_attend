import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/attendance_record.dart';
import '../theme/app_colors.dart';
import 'glass_card.dart';
import 'status_chip.dart';

class AttendanceTile extends StatelessWidget {
  const AttendanceTile({
    required this.record,
    this.showEmployee = false,
    super.key,
  });

  final AttendanceRecord record;
  final bool showEmployee;

  @override
  Widget build(BuildContext context) {
    final date = record.date ?? record.punchIn;
    final color = Theme.of(context).colorScheme.onSurface;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  AppColors.maroonSoft.withOpacity(0.9),
                  AppColors.maroon,
                ],
              ),
            ),
            child: const Icon(Icons.event_available_rounded, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  showEmployee ? record.name : _formatDate(date, record.dateLabel),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  showEmployee
                      ? '${record.employeeId} - ${_formatDate(date, record.dateLabel)}'
                      : '${_formatTime(record.punchIn, record.punchInLabel)} - ${_formatTime(record.punchOut, record.punchOutLabel)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color.withOpacity(0.58),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          StatusChip(status: record.status),
        ],
      ),
    );
  }

  static String _formatDate(DateTime? value, [String fallback = '']) {
    if (value == null) {
      return fallback.isEmpty ? 'No date' : fallback;
    }

    return DateFormat('dd MMM yyyy').format(value);
  }

  static String _formatTime(DateTime? value, [String fallback = '']) {
    if (value == null) {
      return fallback.isEmpty ? '--' : fallback;
    }

    return DateFormat('hh:mm a').format(value);
  }
}
