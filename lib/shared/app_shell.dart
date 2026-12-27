import 'package:flutter/material.dart';

/// One tab in the side rail (wide screens) or the bottom bar (phones).
class ShellDestination {
  const ShellDestination(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Shared layout for the clinic and admin apps.
/// Wide screens get a side rail. Phones get a bottom bar and a drawer.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.destinations,
    required this.pages,
    required this.onSignOut,
  });

  final List<ShellDestination> destinations;
  final List<Widget> pages;
  final VoidCallback onSignOut;

  /// Width from which the side rail replaces the bottom bar.
  static const wideBreakpoint = 900.0;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AppShell.wideBreakpoint;
    // IndexedStack keeps each page's state when switching tabs.
    final body = IndexedStack(index: _index, children: widget.pages);

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: true,
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: [
                for (final d in widget.destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    label: Text(d.label),
                  ),
              ],
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Image.asset('assets/logo.png', height: 56),
              ),
              trailing: TextButton.icon(
                onPressed: widget.onSignOut,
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
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset('assets/logo.png', height: 32),
            const SizedBox(width: 12),
            Text(widget.destinations[_index].label),
          ],
        ),
      ),
      drawer: Drawer(
        child: SafeArea(
          child: ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('تسجيل خروج'),
            onTap: widget.onSignOut,
          ),
        ),
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final d in widget.destinations)
            NavigationDestination(icon: Icon(d.icon), label: d.label),
        ],
      ),
    );
  }
}
