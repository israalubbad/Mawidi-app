import 'package:flutter/material.dart';

import '../../shared/areas.dart';
import '../widgets/app_icon.dart';
import 'patient_area.dart';

const _allAreas = 'كل المناطق';

/// The area pill in the teal bar. Tapping it opens the list of areas.
class AreaButton extends StatelessWidget {
  const AreaButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: PatientArea.current,
      builder: (context, area, _) => TextButton.icon(
        style: TextButton.styleFrom(
          backgroundColor: Colors.white24,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: const StadiumBorder(),
        ),
        onPressed: () => _choose(context, area),
        icon: const AppIcon(AppIcons.pin, size: 17, color: Colors.white),
        label: Text(area ?? _allAreas, style: const TextStyle(fontSize: 13)),
      ),
    );
  }

  void _choose(BuildContext context, String? selected) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
        child: Column(
          children: [
            const Text('اختر المنطقة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final area in [null, ...kAreas])
              ListTile(
                selected: area == selected,
                title: Text(area ?? _allAreas),
                trailing: area == selected ? const AppIcon(AppIcons.check) : null,
                onTap: () {
                  PatientArea.choose(area);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}
