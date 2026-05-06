import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_card.dart';
import '../widgets/screen_header.dart';

class EmployeeListScreen extends StatelessWidget {
  const EmployeeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AppUser>>(
      stream: AppServices.firestore.usersStream(),
      builder: (context, snapshot) {
        final users = snapshot.data ?? [];

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 26),
          itemCount: users.isEmpty ? 2 : users.length + 1,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return const ScreenHeader(
                title: 'Employee List',
                subtitle: 'Tap to view details',
              );
            }

            if (users.isEmpty) {
              return const EmptyState(
                title: 'No users found',
                message: 'Firestore users collection data will appear here.',
                icon: Icons.group_off_rounded,
              );
            }

            final user = users[index - 1];
            return GlassCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.rose.withOpacity(0.18),
                  child: Text(
                    user.fullName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.rose,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                title: Text(
                  user.fullName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                subtitle: Text('${user.employeeId} - ${user.department}'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showDetails(context, user),
              ),
            );
          },
        );
      },
    );
  }

  void _showDetails(BuildContext context, AppUser user) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: GlassCard(
            padding: const EdgeInsets.all(22),
            radius: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.rose.withOpacity(0.18),
                      child: Text(
                        user.fullName.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.rose,
                          fontWeight: FontWeight.w900,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0,
                            ),
                          ),
                          Text(
                            user.role.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.rose,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _DetailLine(label: 'Employee ID', value: user.employeeId),
                _DetailLine(label: 'Email', value: user.email),
                _DetailLine(label: 'Department', value: user.department),
                _DetailLine(label: 'Hourly Rate', value: 'RM ${user.hourlyRate.toStringAsFixed(2)}'),
                _DetailLine(label: 'OT Rate', value: 'RM ${user.overtimeRate.toStringAsFixed(2)}'),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: TextStyle(
                color: color.withOpacity(0.56),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not assigned' : value,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
