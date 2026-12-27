import 'package:flutter/material.dart';

import 'app_shell.dart';

const _mint = Color(0xFFD9F5F1);

/// Side menu for wide screens. The selected highlight covers the whole row,
/// icon and label together.
class SideRail extends StatelessWidget {
  const SideRail({
    super.key,
    required this.destinations,
    required this.selected,
    required this.onSelect,
    required this.onSignOut,
  });

  final List<ShellDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 230,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Image.asset('assets/logo.png', height: 56),
            const SizedBox(height: 24),
            for (var i = 0; i < destinations.length; i++)
              _RailItem(
                icon: destinations[i].icon,
                label: destinations[i].label,
                selected: i == selected,
                color: theme.colorScheme.primary,
                onTap: () => onSelect(i),
              ),
            const Spacer(),
            _RailItem(
              icon: Icons.logout,
              label: 'تسجيل خروج',
              selected: false,
              color: theme.colorScheme.primary,
              onTap: onSignOut,
            ),
          ],
        ),
      ),
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ink = selected ? color : const Color(0xFF526970);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? _mint : Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: ink),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: ink,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
