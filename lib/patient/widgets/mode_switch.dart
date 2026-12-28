import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';
import 'soft_ui.dart';

/// Two or more choices in one rounded bar, with the chosen one in white.
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({super.key, required this.labels, required this.index, required this.onChanged});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFE6EFF0),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [for (var i = 0; i < labels.length; i++) Expanded(child: _item(i))],
      ),
    );
  }

  Widget _item(int i) {
    final on = i == index;
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(i),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? Colors.white : Colors.white.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Text(
            labels[i],
            style: TextStyle(color: on ? kTeal : kMuted, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
