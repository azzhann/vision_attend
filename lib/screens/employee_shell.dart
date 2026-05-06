import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../widgets/app_background.dart';
import 'attendance_history_screen.dart';
import 'employee_dashboard_screen.dart';
import 'employee_salary_screen.dart';
import 'employee_working_hours_screen.dart';
import 'profile_screen.dart';

class EmployeeShell extends StatefulWidget {
  const EmployeeShell({
    required this.user,
    super.key,
  });

  final AppUser user;

  @override
  State<EmployeeShell> createState() => _EmployeeShellState();
}

class _EmployeeShellState extends State<EmployeeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      EmployeeDashboardScreen(
        user: widget.user,
        onOpenHistory: () => setState(() => _index = 1),
        onOpenWorkingHours: () => setState(() => _index = 2),
        onOpenSalary: () => setState(() => _index = 3),
        onOpenProfile: () => setState(() => _index = 4),
      ),
      AttendanceHistoryScreen(user: widget.user),
      EmployeeWorkingHoursScreen(user: widget.user),
      EmployeeSalaryScreen(user: widget.user),
      ProfileScreen(user: widget.user),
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
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule),
            label: 'Hours',
          ),
          NavigationDestination(
            icon: Icon(Icons.payments_outlined),
            selectedIcon: Icon(Icons.payments),
            label: 'Salary',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_circle_outlined),
            selectedIcon: Icon(Icons.account_circle),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
