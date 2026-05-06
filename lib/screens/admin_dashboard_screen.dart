import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/attendance_summary.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_card.dart';
import '../widgets/metric_card.dart';
import '../widgets/screen_header.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({
    required this.user,
    required this.onOpenUsers,
    required this.onOpenAttendance,
    required this.onOpenSalary,
    required this.onOpenReports,
    super.key,
  });

  final AppUser user;
  final VoidCallback onOpenUsers;
  final VoidCallback onOpenAttendance;
  final VoidCallback onOpenSalary;
  final VoidCallback onOpenReports;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AppServices.firestore.usersStream(),
      builder: (context, usersSnapshot) {
        final users = usersSnapshot.data ?? [];

        return StreamBuilder(
          stream: AppServices.firestore.allAttendanceStream(),
          builder: (context, attendanceSnapshot) {
            final records = attendanceSnapshot.data ?? [];
            final summary = AttendanceSummary.fromRecords(
              totalEmployees: users.length,
              records: records,
            );

            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
              children: [
                _AdminAccountHeader(user: user),
                const SizedBox(height: 18),
                const ScreenHeader(
                  title: 'Admin Dashboard',
                  subtitle: 'System overview',
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        title: 'Employees',
                        value: summary.totalEmployees.toString(),
                        icon: Icons.groups_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MetricCard(
                        title: 'Today',
                        value: summary.attendanceToday.toString(),
                        icon: Icons.how_to_reg_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        title: 'Completed',
                        value: summary.completedToday.toString(),
                        icon: Icons.verified_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MetricCard(
                        title: 'Punched In',
                        value: summary.punchedInToday.toString(),
                        icon: Icons.sensors_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _AdminFocusCard(
                  onUsers: onOpenUsers,
                  onAttendance: onOpenAttendance,
                  onSalary: onOpenSalary,
                  onReports: onOpenReports,
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _AdminAccountHeader extends StatelessWidget {
  const _AdminAccountHeader({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final firstName = user.fullName.split(' ').first;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.maroon, AppColors.maroonSoft],
              ),
            ),
            child: Center(
              child: Text(
                firstName.substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  letterSpacing: 0,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome, $firstName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 17,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Administrator',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.58),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: AppColors.maroonSoft.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: AppServices.auth.signOut,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.logout_rounded,
                      color: AppColors.maroonSoft,
                      size: 18,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'Logout',
                      style: TextStyle(
                        color: AppColors.maroonSoft,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminFocusCard extends StatelessWidget {
  const _AdminFocusCard({
    required this.onUsers,
    required this.onAttendance,
    required this.onSalary,
    required this.onReports,
  });

  final VoidCallback onUsers;
  final VoidCallback onAttendance;
  final VoidCallback onSalary;
  final VoidCallback onReports;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Admin Tools',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Quick access for employee, attendance, salary and reports.',
            style: TextStyle(
              color: color.withOpacity(0.6),
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 18),
          Column(
            children: [
              _ToolRow(
                icon: Icons.groups_rounded,
                label: 'Employee Management',
                onTap: onUsers,
              ),
              _ToolRow(
                icon: Icons.receipt_long_rounded,
                label: 'Attendance Records',
                onTap: onAttendance,
              ),
              _ToolRow(
                icon: Icons.payments_rounded,
                label: 'Salary Management',
                onTap: onSalary,
              ),
              _ToolRow(
                icon: Icons.analytics_rounded,
                label: 'Reports & Analytics',
                onTap: onReports,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.lightSurfaceAlt.withOpacity(0.72),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Icon(icon, color: AppColors.maroonSoft, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: color.withOpacity(0.42)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
