import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Main layout for the clinic website.
/// Wide screens: side navigation rail. Phones: bottom bar and a drawer.
class ClinicShell extends StatefulWidget {
  const ClinicShell({super.key});

  /// Width from which the side rail replaces the bottom bar.
  static const wideBreakpoint = 900.0;

  @override
  State<ClinicShell> createState() => _ClinicShellState();
}

class _ClinicShellState extends State<ClinicShell> {
  static const _pages = [
    _ShellPage('الرئيسية', Icons.dashboard_outlined),
    _ShellPage('الأقسام', Icons.apartment_outlined),
    _ShellPage('الأطباء', Icons.medical_services_outlined),
    _ShellPage('الحجوزات', Icons.event_note_outlined),
    _ShellPage('الإعدادات', Icons.settings_outlined),
  ];

  int _index = 0;

  Future<void> _signOut() => FirebaseAuth.instance.signOut();

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= ClinicShell.wideBreakpoint;
    final page = _pages[_index];
    // Placeholder body until each section is built.
    final body = Center(
      child: Text(page.title, style: Theme.of(context).textTheme.headlineSmall),
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: true,
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final p in _pages)
                  NavigationRailDestination(
                    icon: Icon(p.icon),
                    label: Text(p.title),
                  ),
              ],
              trailing: TextButton.icon(
                onPressed: _signOut,
                icon: const Icon(Icons.logout),
                label: const Text('تسجيل خروج'),
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(page.title)),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('تسجيل خروج'),
                onTap: _signOut,
              ),
            ],
          ),
        ),
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final p in _pages)
            NavigationDestination(icon: Icon(p.icon), label: p.title),
        ],
      ),
    );
  }
}

class _ShellPage {
  const _ShellPage(this.title, this.icon);

  final String title;
  final IconData icon;
}
