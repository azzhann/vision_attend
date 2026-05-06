import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/app_environment.dart';
import '../services/app_services.dart';
import '../theme/app_colors.dart';
import '../widgets/gradient_button.dart';

enum _AuthMode { login, register }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _employeeIdController = TextEditingController();
  final _departmentController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  _AuthMode _mode = _AuthMode.login;
  bool _isLoading = false;
  bool _obscurePassword = true;

  bool get _isRegister => _mode == _AuthMode.register;

  @override
  void dispose() {
    _nameController.dispose();
    _employeeIdController.dispose();
    _departmentController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (_isRegister) {
        await AppServices.auth.registerEmployee(
          fullName: _nameController.text,
          employeeId: _employeeIdController.text,
          email: _emailController.text,
          password: _passwordController.text,
          department: _departmentController.text,
        );
      } else {
        await AppServices.auth.signIn(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
      }
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _sendPasswordReset() async {
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();

    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your email first.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AppServices.auth.sendPasswordReset(email: email);

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'If $email is registered, Firebase will send a reset link. Check inbox and spam.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _setMode(_AuthMode mode) {
    if (_mode == mode) {
      return;
    }

    _formKey.currentState?.reset();
    setState(() {
      _mode = mode;
      _isLoading = false;
      _obscurePassword = true;
      _nameController.clear();
      _employeeIdController.clear();
      _departmentController.clear();
      _emailController.clear();
      _passwordController.clear();
    });
  }

  void _useEmployeeDemo() {
    _setMode(_AuthMode.login);
    _emailController.text = 'mir@visionattend.com';
    _passwordController.text = 'password123';
  }

  void _useAdminDemo() {
    _setMode(_AuthMode.login);
    _emailController.text = 'admin@visionattend.com';
    _passwordController.text = 'password123';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Stack(
        children: [
          const _AuthBackdrop(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight - 46),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _HeroIntro(),
                            const SizedBox(height: 24),
                            _AuthPanel(
                              mode: _mode,
                              formKey: _formKey,
                              nameController: _nameController,
                              employeeIdController: _employeeIdController,
                              departmentController: _departmentController,
                              emailController: _emailController,
                              passwordController: _passwordController,
                              obscurePassword: _obscurePassword,
                              isLoading: _isLoading,
                              onTogglePassword: () {
                                setState(() => _obscurePassword = !_obscurePassword);
                              },
                              onSubmit: _submit,
                              onForgotPassword: _sendPasswordReset,
                              onChangeMode: _setMode,
                              onUseEmployee: _useEmployeeDemo,
                              onUseAdmin: _useAdminDemo,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthBackdrop extends StatelessWidget {
  const _AuthBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFFBFC),
                  Color(0xFFF8F0F3),
                  Color(0xFFFFFFFF),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -104,
          left: -80,
          right: -80,
          height: 292,
          child: ClipPath(
            clipper: _HeroCurveClipper(),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF4D0719),
                    AppColors.maroon,
                    AppColors.maroonSoft,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 44,
          right: -74,
          child: _BlurCircle(size: 210, color: Colors.white.withOpacity(0.18)),
        ),
        Positioned(
          top: 152,
          left: -78,
          child: _BlurCircle(size: 158, color: AppColors.maroon.withOpacity(0.18)),
        ),
        Positioned(
          bottom: 90,
          right: -90,
          child: _BlurCircle(size: 220, color: AppColors.rose.withOpacity(0.14)),
        ),
      ],
    );
  }
}

class _BlurCircle extends StatelessWidget {
  const _BlurCircle({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: Colors.white.withOpacity(0.18), width: 20),
        ),
      ),
    );
  }
}

class _HeroIntro extends StatelessWidget {
  const _HeroIntro();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _BrandMark(size: 54),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'VisionAttend',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withOpacity(0.18)),
                ),
                child: const Text(
                  'LIVE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 38),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.94),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AppColors.maroon.withOpacity(0.08)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.maroon.withOpacity(0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Smart attendance,\nclean payroll.',
                  style: TextStyle(
                    color: AppColors.darkText,
                    fontSize: 30,
                    height: 1.04,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Secure staff access for attendance, working hours and salary records.',
                  style: TextStyle(
                    color: AppColors.darkText.withOpacity(0.62),
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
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

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: Colors.white.withOpacity(0.26)),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'VA',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 17,
            letterSpacing: 0,
          ),
        ),
      ),
    );
  }
}

class _AuthPanel extends StatelessWidget {
  const _AuthPanel({
    required this.mode,
    required this.formKey,
    required this.nameController,
    required this.employeeIdController,
    required this.departmentController,
    required this.emailController,
    required this.passwordController,
    required this.obscurePassword,
    required this.isLoading,
    required this.onTogglePassword,
    required this.onSubmit,
    required this.onForgotPassword,
    required this.onChangeMode,
    required this.onUseEmployee,
    required this.onUseAdmin,
  });

  final _AuthMode mode;
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController employeeIdController;
  final TextEditingController departmentController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool obscurePassword;
  final bool isLoading;
  final VoidCallback onTogglePassword;
  final VoidCallback onSubmit;
  final VoidCallback onForgotPassword;
  final ValueChanged<_AuthMode> onChangeMode;
  final VoidCallback onUseEmployee;
  final VoidCallback onUseAdmin;

  bool get isRegister => mode == _AuthMode.register;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.72),
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: AppColors.maroon.withOpacity(0.13),
            blurRadius: 34,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.maroon.withOpacity(0.07)),
        ),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ModeSwitch(mode: mode, onChanged: onChangeMode),
              const SizedBox(height: 22),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _PanelHeader(
                  key: ValueKey(mode),
                  title: isRegister ? 'Create Account' : 'Welcome Back',
                  subtitle: isRegister
                      ? 'Register staff profile into Firebase'
                      : 'Access your attendance workspace',
                  icon: isRegister ? Icons.person_add_alt_1_rounded : Icons.login_rounded,
                ),
              ),
              const SizedBox(height: 18),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 240),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: isRegister
                    ? Column(
                        key: const ValueKey('register-fields'),
                        children: [
                          _InputGap(
                            child: TextFormField(
                              controller: nameController,
                              inputFormatters: const [_UpperCaseTextFormatter()],
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(
                                label: 'Full name',
                                icon: Icons.person_outline_rounded,
                              ),
                              validator: _required,
                            ),
                          ),
                          _InputGap(
                            child: TextFormField(
                              controller: employeeIdController,
                              inputFormatters: const [_UpperCaseTextFormatter()],
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(
                                label: 'Employee ID',
                                icon: Icons.badge_outlined,
                              ),
                              validator: _required,
                            ),
                          ),
                          _InputGap(
                            child: TextFormField(
                              controller: departmentController,
                              inputFormatters: const [_UpperCaseTextFormatter()],
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.next,
                              decoration: _inputDecoration(
                                label: 'Department',
                                icon: Icons.apartment_rounded,
                              ),
                              validator: _required,
                            ),
                          ),
                        ],
                      )
                    : const SizedBox.shrink(key: ValueKey('login-fields')),
              ),
              _InputGap(
                child: TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    label: 'Email ID',
                    icon: Icons.mail_outline_rounded,
                  ),
                  validator: (value) {
                    final email = value?.trim() ?? '';
                    if (!email.contains('@')) {
                      return 'Enter a valid email.';
                    }
                    return null;
                  },
                ),
              ),
              _InputGap(
                child: TextFormField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => onSubmit(),
                  decoration: _inputDecoration(
                    label: 'Password',
                    icon: Icons.lock_outline_rounded,
                    suffix: IconButton(
                      onPressed: onTogglePassword,
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if ((value ?? '').length < 6) {
                      return 'Password must be at least 6 characters.';
                    }
                    return null;
                  },
                ),
              ),
              if (!isRegister) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: isLoading ? null : onForgotPassword,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.maroonSoft,
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                    ),
                    child: const Text(
                      'Forgot password?',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
              ] else
                const SizedBox(height: 8),
              GradientButton(
                label: isRegister ? 'Create Account' : 'Sign In',
                icon: isRegister
                    ? Icons.person_add_alt_1_rounded
                    : Icons.arrow_forward_rounded,
                isLoading: isLoading,
                onPressed: onSubmit,
              ),
              if (!AppEnvironment.firebaseReady) ...[
                const SizedBox(height: 18),
                _DemoAccessRow(
                  onUseEmployee: onUseEmployee,
                  onUseAdmin: onUseAdmin,
                ),
              ],
              const SizedBox(height: 16),
              _AuthFooter(
                isRegister: isRegister,
                onChangeMode: onChangeMode,
              ),
              const SizedBox(height: 8),
              Text(
                isRegister
                    ? 'Employee ID will be saved in uppercase for Python attendance matching.'
                    : 'Session stays active until you logout.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color.withOpacity(0.46),
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFFF4EDF0),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppColors.maroon.withOpacity(0.08)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: AppColors.maroon.withOpacity(0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.maroonSoft, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.rose),
      ),
    );
  }

  static String? _required(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Required field.';
    }
    return null;
  }
}

class _PanelHeader extends StatelessWidget {
  const _PanelHeader({
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.maroonSoft.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, color: AppColors.maroonSoft),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color.withOpacity(0.56),
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InputGap extends StatelessWidget {
  const _InputGap({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: child,
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  const _UpperCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({
    required this.mode,
    required this.onChanged,
  });

  final _AuthMode mode;
  final ValueChanged<_AuthMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.lightSurfaceAlt,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTab(
              label: 'Login',
              icon: Icons.login_rounded,
              active: mode == _AuthMode.login,
              onTap: () => onChanged(_AuthMode.login),
            ),
          ),
          Expanded(
            child: _ModeTab(
              label: 'Register',
              icon: Icons.person_add_alt_1_rounded,
              active: mode == _AuthMode.register,
              onTap: () => onChanged(_AuthMode.register),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 48,
        decoration: BoxDecoration(
          color: active ? AppColors.maroonSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.maroonSoft.withOpacity(0.22),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: active ? Colors.white : AppColors.darkText.withOpacity(0.54),
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: active ? Colors.white : AppColors.darkText.withOpacity(0.62),
                fontWeight: FontWeight.w900,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthFooter extends StatelessWidget {
  const _AuthFooter({
    required this.isRegister,
    required this.onChangeMode,
  });

  final bool isRegister;
  final ValueChanged<_AuthMode> onChangeMode;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: () {
          onChangeMode(isRegister ? _AuthMode.login : _AuthMode.register);
        },
        child: Text(
          isRegister
              ? 'Already have an account? Login'
              : "Don't have an account? Register",
          style: const TextStyle(
            color: AppColors.maroonSoft,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _DemoAccessRow extends StatelessWidget {
  const _DemoAccessRow({
    required this.onUseEmployee,
    required this.onUseAdmin,
  });

  final VoidCallback onUseEmployee;
  final VoidCallback onUseAdmin;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _DemoButton(
            label: 'Employee',
            icon: Icons.person_outline_rounded,
            onTap: onUseEmployee,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _DemoButton(
            label: 'Admin',
            icon: Icons.admin_panel_settings_outlined,
            onTap: onUseAdmin,
          ),
        ),
      ],
    );
  }
}

class _DemoButton extends StatelessWidget {
  const _DemoButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.maroonSoft.withOpacity(0.08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 46,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.maroonSoft, size: 18),
              const SizedBox(width: 7),
              Text(
                '$label Demo',
                style: const TextStyle(
                  color: AppColors.maroonSoft,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 42)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 20,
        size.width,
        size.height - 42,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
