import 'package:flutter/material.dart';

import '../authentication/auth_service.dart';
import '../login/login_screen.dart';
import '../models/user_model.dart';
import '../repositories/visit_repository.dart';
import '../widgets/clinic_auth_widgets.dart';
import '../widgets/visit_queue_list.dart';

class NurseDashboard extends StatefulWidget {
  const NurseDashboard({required this.visitRepository, super.key});

  final VisitRepository visitRepository;

  @override
  State<NurseDashboard> createState() => _NurseDashboardState();
}

class _NurseDashboardState extends State<NurseDashboard> {
  final _authService = AuthService();
  bool _isCheckingAccess = true;
  String? _accessError;
  int _selectedIndex = 0;
  late UserModel _nurse;

  static const _titles = ['Visits', 'Queue', 'Profile / Logout'];

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingAccess) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: clinicMaroon)),
      );
    }

    if (_accessError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Unable to verify your session.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _checkAccess,
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final wideLayout = constraints.maxWidth >= 900;
        if (wideLayout) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: Stack(
              fit: StackFit.expand,
              children: [
                const ClinicBackground(),
                SafeArea(
                  child: Row(
                    children: [
                      _NurseSidebar(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: (index) {
                          setState(() => _selectedIndex = index);
                        },
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            _NurseHeader(title: _titles[_selectedIndex]),
                            Expanded(
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
                                  ),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 1120,
                                    ),
                                    child: _selectedPage(),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            fit: StackFit.expand,
            children: [
              const ClinicBackground(),
              SafeArea(
                child: Column(
                  children: [
                    _NurseHeader(title: _titles[_selectedIndex]),
                    Expanded(child: _selectedPage()),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.medical_services_outlined),
                selectedIcon: Icon(Icons.medical_services),
                label: 'Visits',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline),
                selectedIcon: Icon(Icons.people),
                label: 'Queue',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile / Logout',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _selectedPage() {
    return switch (_selectedIndex) {
      0 => VisitQueueList(
        repository: widget.visitRepository,
        waitingOnly: false,
      ),
      1 => VisitQueueList(
        repository: widget.visitRepository,
        waitingOnly: true,
      ),
      _ => _profilePage(),
    };
  }

  Widget _profilePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your account',
                style: TextStyle(
                  color: clinicInk,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Account details for clinic staff.',
                style: TextStyle(color: clinicMuted, fontSize: 14),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: clinicSurface,
                  border: Border.all(color: clinicBorder),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _nurse.name,
                      style: const TextStyle(
                        color: clinicInk,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Nurse',
                      style: TextStyle(color: clinicMuted, fontSize: 13),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(height: 1, color: clinicBorder),
                    ),
                    const Text(
                      'EMPLOYEE ID',
                      style: TextStyle(
                        color: clinicMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _nurse.id,
                      style: const TextStyle(
                        color: clinicInk,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                key: const Key('nurse-logout-button'),
                onPressed: _logout,
                icon: const Icon(Icons.logout_outlined, size: 18),
                label: const Text('Log out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: clinicMaroon,
                  side: const BorderSide(color: clinicBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _checkAccess() async {
    setState(() {
      _isCheckingAccess = true;
      _accessError = null;
    });

    try {
      final user = await _authService.getCurrentUser(
        requiredRole: UserRole.nurse,
      );
      if (!mounted) return;

      if (user == null) {
        Navigator.of(context).pushAndRemoveUntil<void>(
          MaterialPageRoute<void>(
            builder: (_) =>
                LoginScreen(visitRepository: widget.visitRepository),
          ),
          (_) => false,
        );
        return;
      }

      _nurse = user;
      setState(() => _isCheckingAccess = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isCheckingAccess = false;
        _accessError = 'Unable to verify your session.';
      });
    }
  }

  Future<void> _logout() async {
    try {
      await _authService.logout();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) => LoginScreen(visitRepository: widget.visitRepository),
        ),
        (_) => false,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not log out. Please try again.')),
      );
    }
  }
}

class _NurseSidebar extends StatelessWidget {
  const _NurseSidebar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 224,
      decoration: const BoxDecoration(
        color: clinicSurface,
        border: Border(right: BorderSide(color: clinicBorder)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                Image.asset(
                  'assets/cit logo.png',
                  width: 34,
                  height: 34,
                  semanticLabel: 'CIT logo',
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'WILDCATS CLINIC',
                    style: TextStyle(
                      color: clinicMaroon,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 0, 0, 8),
            child: Text(
              'CLINIC WORKSPACE',
              style: TextStyle(
                color: clinicMuted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
          _SidebarItem(
            label: 'Visits',
            icon: Icons.medical_services_outlined,
            selected: selectedIndex == 0,
            onTap: () => onDestinationSelected(0),
          ),
          _SidebarItem(
            label: 'Queue',
            icon: Icons.people_outline,
            selected: selectedIndex == 1,
            onTap: () => onDestinationSelected(1),
          ),
          _SidebarItem(
            label: 'Profile / Logout',
            icon: Icons.person_outline,
            selected: selectedIndex == 2,
            onTap: () => onDestinationSelected(2),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'Clinic visit log',
              style: TextStyle(color: clinicMuted, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: clinicSurface,
      child: ListTile(
        onTap: onTap,
        selected: selected,
        selectedTileColor: clinicSoftRose,
        selectedColor: clinicMaroon,
        leading: Icon(icon, size: 19),
        title: Text(label, style: const TextStyle(fontSize: 13)),
        minLeadingWidth: 18,
        minTileHeight: 46,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class _NurseHeader extends StatelessWidget {
  const _NurseHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: clinicSurface,
        border: Border(bottom: BorderSide(color: clinicBorder)),
      ),
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
      child: Row(
        children: [
          Image.asset(
            'assets/cit logo.png',
            width: 34,
            height: 34,
            semanticLabel: 'CIT logo',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'WILDCATS CLINIC',
                  style: TextStyle(
                    color: clinicMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    color: clinicInk,
                    fontSize: 18,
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
