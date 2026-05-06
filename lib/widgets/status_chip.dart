import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({
    required this.status,
    super.key,
  });

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toLowerCase().replaceAll('_', ' ');
    final isCompleted = normalized == 'completed' || normalized == 'complete';
    final isPunchedIn = normalized == 'punched in' ||
        normalized == 'punch in' ||
        normalized == 'checked in' ||
        normalized == 'check in' ||
        normalized == 'active';
    final color = isCompleted
        ? AppColors.success
        : isPunchedIn
            ? AppColors.rose
            : AppColors.warning;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.42)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
