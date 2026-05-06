import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../widgets/app_background.dart';
import 'admin_dashboard_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_salary_screen.dart';
import 'all_attendance_screen.dart';
import 'employee_list_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({
    required this.user,
    super.key,
  });

  final AppUser user;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      AdminDashboardScreen(
        user: widget.user,
        onOpenUsers: () => setState(() => _index = 1),
        onOpenAttendance: () => setState(() => _index = 2),
        onOpenSalary: () => setState(() => _index = 3),
        onOpenReports: () => setState(() => _index = 4),
      ),
      const EmployeeListScreen(),
      const AllAttendanceScreen(),
      const AdminSalaryScreen(),
      const AdminReportsScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: AppBackground(
        child: IndexedStack(
          index: _index,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Users',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Records',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Salary',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
