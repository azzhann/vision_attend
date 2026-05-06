import 'dart:async';

import 'package:flutter/material.dart';

import '../models/auth_session.dart';
import '../services/app_services.dart';
import 'admin_shell.dart';
import 'employee_shell.dart';
import 'login_screen.dart';
import 'splash_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() => _showSplash = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return const SplashScreen();
    }

    return StreamBuilder<AuthSession?>(
      stream: AppServices.auth.authStateChanges(),
      builder: (context, authSnapshot) {
        final session = authSnapshot.data;
        if (session == null) {
          return const LoginScreen();
        }

        return StreamBuilder(
          stream: AppServices.firestore.userById(
            uid: session.uid,
            email: session.email,
          ),
          builder: (context, userSnapshot) {
            if (userSnapshot.hasError) {
              return const LoginScreen();
            }

            if (!userSnapshot.hasData) {
              return const SplashScreen();
            }

            final appUser = userSnapshot.data!;
            if (appUser.isAdmin) {
              return AdminShell(user: appUser);
            }

            return EmployeeShell(user: appUser);
          },
        );
      },
    );
  }
}
