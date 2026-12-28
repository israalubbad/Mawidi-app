import 'package:flutter/material.dart';

/// Teal header from the prototype: a deep gradient with rounded bottom corners.
class PatientHeader extends StatelessWidget {
  const PatientHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 24, 20, 22),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF115E59), Color(0xFF0A4C47), Color(0xFF033C37)],
          stops: [0, 0.55, 1],
        ),
      ),
      child: child,
    );
  }
}
