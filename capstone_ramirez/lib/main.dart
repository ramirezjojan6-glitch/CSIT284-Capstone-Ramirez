import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'authentication/auth_service.dart';
import 'login/login_screen.dart';
import 'models/user_model.dart';
import 'nurse/nurse_dashboard.dart';
import 'repositories/visit_repository.dart';
import 'student/student_dashboard.dart';
import 'widgets/clinic_auth_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: kIsWeb
        ? const FirebaseOptions(
            apiKey: 'AIzaSyBpJdyM4-ZT2UMZ05vXkzoDwRAQ5jaTvnA',
            appId: '1:168452947762:android:b66a73fea846f15630e12b',
            messagingSenderId: '168452947762',
            projectId: 'clinic-log-visit',
            storageBucket: 'clinic-log-visit.firebasestorage.app',
          )
        : null,
  );
  runApp(MyApp(visitRepository: VisitRepository()));
}

class MyApp extends StatelessWidget {
  const MyApp({required this.visitRepository, super.key});

  final VisitRepository visitRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: clinicTheme,
      home: SessionGate(visitRepository: visitRepository),
    );
  }
}

class SessionGate extends StatefulWidget {
  const SessionGate({required this.visitRepository, super.key});

  final VisitRepository visitRepository;

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  final _authService = AuthService();
  late Future<UserModel?> _restoreFuture;

  @override
  void initState() {
    super.initState();
    _restoreFuture = _authService.restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserModel?>(
      future: _restoreFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _StartupScreen();
        }

        if (snapshot.hasError) {
          return _StartupError(onRetry: _retry);
        }

        final user = snapshot.data;
        if (user == null) {
          return LoginScreen(visitRepository: widget.visitRepository);
        }

        return user.role == UserRole.student
            ? StudentDashboard(visitRepository: widget.visitRepository)
            : NurseDashboard(visitRepository: widget.visitRepository);
      },
    );
  }

  void _retry() {
    setState(() {
      _restoreFuture = _authService.restoreSession();
    });
  }
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator(color: clinicMaroon)),
    );
  }
}

class _StartupError extends StatelessWidget {
  const _StartupError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Unable to restore your session.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                TextButton(onPressed: onRetry, child: const Text('Try again')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
