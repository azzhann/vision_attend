import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../widgets/app_logo.dart';
import '../widgets/glass_card.dart';
import '../widgets/screen_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    required this.user,
    super.key,
  });

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
      children: [
        const ScreenHeader(
          title: 'Profile',
          subtitle: 'Employee identity',
        ),
        const SizedBox(height: 18),
        GlassCard(
          padding: const EdgeInsets.all(24),
          radius: 24,
          child: Column(
            children: [
              const AppLogo(size: 104),
              const SizedBox(height: 18),
              Text(
                user.fullName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.rose.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  user.role.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.rose,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _InfoCard(label: 'Employee ID', value: user.employeeId, icon: Icons.badge_rounded),
        _InfoCard(label: 'Email', value: user.email, icon: Icons.mail_rounded),
        _InfoCard(label: 'Department', value: user.department, icon: Icons.apartment_rounded),
        _InfoCard(label: 'Hourly Rate', value: 'RM ${user.hourlyRate.toStringAsFixed(2)} / hour', icon: Icons.payments_rounded),
        _InfoCard(label: 'Overtime Rate', value: 'RM ${user.overtimeRate.toStringAsFixed(2)} / hour', icon: Icons.more_time_rounded),
        const SizedBox(height: 8),
        _ProfileAction(
          icon: Icons.lock_reset_rounded,
          title: 'Change Password',
          subtitle: 'Use forgot password on login screen',
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Logout first, then use Forgot password on the login screen.'),
              ),
            );
          },
        ),
        _ProfileAction(
          icon: Icons.info_rounded,
          title: 'About App',
          subtitle: 'Attendance, working hours and salary view',
          onTap: () {
            showAboutDialog(
              context: context,
              applicationName: 'VisionAttend',
              applicationVersion: '1.0.0',
              children: const [
                Text('AI attendance mobile app for employee records, working hours and salary estimates.'),
              ],
            );
          },
        ),
        _ProfileAction(
          icon: Icons.logout_rounded,
          title: 'Logout',
          subtitle: 'Sign out from this device',
          isDanger: true,
          onTap: AppServices.auth.signOut,
        ),
      ],
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDanger = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDanger;

  @override
  Widget build(BuildContext context) {
    final color = isDanger ? Colors.red.shade700 : AppColors.maroonSoft;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: isDanger ? color : textColor,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: textColor.withOpacity(0.56),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: textColor.withOpacity(0.42)),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.maroonSoft.withOpacity(0.22),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: AppColors.rose),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color.withOpacity(0.58),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value.isEmpty ? 'Not assigned' : value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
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
