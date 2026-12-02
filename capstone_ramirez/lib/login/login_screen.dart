import 'package:flutter/material.dart';

import '../authentication/auth_service.dart';
import '../models/user_model.dart';
import '../nurse/nurse_dashboard.dart';
import '../repositories/visit_repository.dart';
import '../student/student_dashboard.dart';
import '../widgets/clinic_auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.visitRepository, super.key});

  final VisitRepository visitRepository;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _authService = AuthService();
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isSubmitting = false;
  String? _message;
  UserRole? _selectedRole;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const ClinicBackground(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 1000;
                final content = Container(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: clinicSurface,
                    border: Border.all(color: clinicBorder),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: isWide
                      ? IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Expanded(
                                flex: 5,
                                child: _ClinicBrandPanel(compact: false),
                              ),
                              Expanded(
                                flex: 6,
                                child: _buildLoginForm(isWide: true),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const _ClinicBrandPanel(compact: true),
                            _buildLoginForm(isWide: false),
                          ],
                        ),
                );

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: constraints.maxWidth < 480 ? 14 : 32,
                    vertical: constraints.maxHeight < 700 ? 16 : 32,
                  ),
                  child: Center(child: content),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm({required bool isWide}) {
    return Padding(
      padding: EdgeInsets.all(isWide ? 48 : 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Welcome back',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sign in with your clinic account.',
                style: TextStyle(color: clinicMuted, fontSize: 14),
              ),
              const SizedBox(height: 28),
              const Text(
                'Account type',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _RoleCard(
                      key: const Key('student-role-option'),
                      role: UserRole.student,
                      icon: Icons.school_outlined,
                      isSelected: _selectedRole == UserRole.student,
                      enabled: !_isSubmitting,
                      onTap: () => setState(() {
                        _selectedRole = UserRole.student;
                        _message = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _RoleCard(
                      key: const Key('nurse-role-option'),
                      role: UserRole.nurse,
                      icon: Icons.medical_services_outlined,
                      isSelected: _selectedRole == UserRole.nurse,
                      enabled: !_isSubmitting,
                      onTap: () => setState(() {
                        _selectedRole = UserRole.nurse;
                        _message = null;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'ID number',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 7),
              ClinicAuthInput(
                fieldKey: const Key('id-number-field'),
                controller: _idController,
                hintText: 'Enter your ID number',
                keyboardType: TextInputType.text,
                enabled: !_isSubmitting,
                prefixIcon: const Icon(Icons.badge_outlined),
              ),
              const SizedBox(height: 16),
              const Text(
                'Password',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 7),
              ClinicAuthInput(
                fieldKey: const Key('password-field'),
                controller: _passwordController,
                hintText: 'Enter your password',
                obscureText: !_isPasswordVisible,
                enabled: !_isSubmitting,
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  key: const Key('toggle-password-visibility'),
                  tooltip: _isPasswordVisible
                      ? 'Hide password'
                      : 'Show password',
                  onPressed: _isSubmitting
                      ? null
                      : () => setState(
                          () => _isPasswordVisible = !_isPasswordVisible,
                        ),
                  icon: Icon(
                    _isPasswordVisible
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: clinicMuted,
                    size: 19,
                  ),
                ),
              ),
              if (_message != null) ...[
                const SizedBox(height: 12),
                Text(
                  _message!,
                  key: const Key('login-error-message'),
                  style: const TextStyle(
                    color: Color(0xFFAD3D36),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              ClinicAuthButton(
                key: const Key('login-submit-button'),
                label: _selectedRole == null
                    ? 'Log in'
                    : 'Log in as ${_selectedRole!.label}',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final id = _idController.text.trim();
    final password = _passwordController.text;
    final message = _selectedRole == null
        ? 'Select whether you are a Student or Nurse.'
        : id.isEmpty && password.isEmpty
        ? 'Enter your ID number and password.'
        : id.isEmpty
        ? 'Enter your ID number.'
        : password.isEmpty
        ? 'Enter your password.'
        : null;

    if (message != null) {
      setState(() => _message = message);
      return;
    }

    setState(() {
      _isSubmitting = true;
      _message = null;
    });

    try {
      final user = await _authService.login(
        id,
        password,
        requiredRole: _selectedRole,
      );
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) => user.role == UserRole.student
              ? StudentDashboard(visitRepository: widget.visitRepository)
              : NurseDashboard(visitRepository: widget.visitRepository),
        ),
        (_) => false,
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _message = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _message = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}

class _ClinicBrandPanel extends StatelessWidget {
  const _ClinicBrandPanel({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        color: clinicMaroon,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Image.asset(
              'assets/cit logo.png',
              width: 42,
              height: 42,
              semanticLabel: 'CIT logo',
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WILDCATS CLINIC',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Cebu Institute of Technology - University',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      color: clinicMaroon,
      padding: const EdgeInsets.all(36),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 590),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/cit logo.png',
                  width: 48,
                  height: 48,
                  semanticLabel: 'CIT logo',
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'WILDCATS CLINIC',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 44),
            const Text(
              'STUDENT HEALTH SERVICES',
              style: TextStyle(
                color: Color(0xFFE9DCCF),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'A simpler way to check in.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 30,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Record your visit and follow your place in the clinic queue.',
              style: TextStyle(
                color: Color(0xFFE9DCCF),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/clinic.webp',
                width: double.infinity,
                height: 190,
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.role,
    required this.icon,
    required this.isSelected,
    required this.enabled,
    required this.onTap,
    super.key,
  });

  final UserRole role;
  final IconData icon;
  final bool isSelected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: enabled ? onTap : null,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          backgroundColor: isSelected ? clinicSoftRose : clinicSurface,
          foregroundColor: clinicMaroon,
          side: BorderSide(
            color: isSelected ? clinicMaroon : clinicBorder,
            width: isSelected ? 1.4 : 1,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: clinicMaroon),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                role.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check, size: 17, color: clinicMaroon),
          ],
        ),
      ),
    );
  }
}
