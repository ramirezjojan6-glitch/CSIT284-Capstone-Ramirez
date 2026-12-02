import 'package:flutter/material.dart';

import 'clinic_auth_widgets.dart';

class StudentLogHeader extends StatelessWidget {
  const StudentLogHeader({
    required this.topInset,
    required this.studentName,
    required this.studentId,
    required this.onLogout,
    super.key,
  });

  final double topInset;
  final String studentName;
  final String studentId;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 480;
        return Container(
          decoration: const BoxDecoration(
            color: clinicSurface,
            border: Border(bottom: BorderSide(color: clinicBorder)),
          ),
          padding: EdgeInsets.fromLTRB(20, topInset + 10, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/cit logo.png',
                    width: 38,
                    height: 38,
                    semanticLabel: 'CIT logo',
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'WILDCATS CLINIC',
                      style: TextStyle(
                        color: clinicMaroon,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.45,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (compact)
                    IconButton(
                      key: const Key('student-logout-button'),
                      tooltip: 'Log out',
                      onPressed: onLogout,
                      icon: const Icon(Icons.logout_outlined),
                      color: clinicMuted,
                    )
                  else
                    TextButton.icon(
                      key: const Key('student-logout-button'),
                      onPressed: onLogout,
                      icon: const Icon(Icons.logout_outlined, size: 18),
                      label: const Text('Log out'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                studentName == 'Demo Student'
                    ? 'Welcome, Student!'
                    : 'Welcome, $studentName!',
                style: const TextStyle(
                  color: clinicInk,
                  fontSize: 22,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Student ID  ·  $studentId',
                style: const TextStyle(
                  color: clinicMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
