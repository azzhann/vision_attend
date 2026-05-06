import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_user.dart';
import '../models/attendance_record.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/status_chip.dart';

class EmployeeDashboardScreen extends StatelessWidget {
  const EmployeeDashboardScreen({
    required this.user,
    required this.onOpenHistory,
    required this.onOpenWorkingHours,
    required this.onOpenSalary,
    required this.onOpenProfile,
    super.key,
  });

  final AppUser user;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenWorkingHours;
  final VoidCallback onOpenSalary;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
      children: [
        _DashboardHero(user: user, onOpenProfile: onOpenProfile),
        const SizedBox(height: 16),
        StreamBuilder<AttendanceRecord?>(
          stream: AppServices.firestore.todayAttendanceStream(user.employeeId),
          builder: (context, snapshot) {
            return _TodayCard(record: snapshot.data);
          },
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.18,
          children: [
            _QuickAction(
              title: 'Attendance',
              subtitle: 'History',
              icon: Icons.assignment_turned_in_rounded,
              onTap: onOpenHistory,
            ),
            _QuickAction(
              title: 'Salary',
              subtitle: 'Information',
              icon: Icons.payments_rounded,
              onTap: onOpenSalary,
            ),
            _QuickAction(
              title: 'Working',
              subtitle: 'Hours',
              icon: Icons.schedule_rounded,
              onTap: onOpenWorkingHours,
            ),
            _QuickAction(
              title: 'Profile',
              subtitle: 'Settings',
              icon: Icons.person_rounded,
              onTap: onOpenProfile,
            ),
          ],
        ),
      ],
    );
  }
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({
    required this.user,
    required this.onOpenProfile,
  });

  final AppUser user;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final firstName = user.fullName.split(' ').first;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.wine, AppColors.maroon],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.maroon.withOpacity(0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hello,',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.76),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  firstName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${user.employeeId} - ${user.department}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.72),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Material(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              onTap: onOpenProfile,
              borderRadius: BorderRadius.circular(18),
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Icon(Icons.person_rounded, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.record});

  final AttendanceRecord? record;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    final status = record == null
        ? 'No Record'
        : record!.isCompleted
            ? 'Completed'
            : record!.isPunchedIn
                ? 'Punched In'
                : record!.status;

    return GlassCard(
      padding: const EdgeInsets.all(18),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Today',
                  style: TextStyle(
                    color: color.withOpacity(0.58),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              StatusChip(status: status),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _CheckBox(
                  title: 'Check In',
                  value: _formatTime(record?.punchIn, record?.punchInLabel ?? ''),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CheckBox(
                  title: 'Check Out',
                  value: _formatTime(record?.punchOut, record?.punchOutLabel ?? ''),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatTime(DateTime? value, String fallback) {
    if (value == null) {
      return fallback.isEmpty ? '--:--' : fallback;
    }

    return DateFormat('hh:mm a').format(value);
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceAlt.withOpacity(0.72),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: color.withOpacity(0.54),
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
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

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 10,
      shadowColor: Colors.black.withOpacity(0.06),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.maroonSoft.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: AppColors.maroonSoft),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color.withOpacity(0.58),
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
