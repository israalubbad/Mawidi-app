import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Outline icons for departments, drawn in the prototype's line style.
/// Each entry is (svg body, Arabic label). The key is saved in Firestore.
/// "COLOR" in the bodies is replaced with the widget's color.
const departmentIcons = <String, (String, String)>{
  'heart': (
    '<path d="M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z"/>',
    'القلب',
  ),
  'internal': (
    '<path d="M4.8 2.3A.3.3 0 1 0 5 2H4a2 2 0 0 0-2 2v5a6 6 0 0 0 6 6 6 6 0 0 0 6-6V4a2 2 0 0 0-2-2h-1a.2.2 0 1 0 .3.3"/>'
        '<path d="M8 15v1a6 6 0 0 0 6 6 6 6 0 0 0 6-6v-4"/><circle cx="20" cy="10" r="2"/>',
    'الباطنية',
  ),
  'tooth': (
    '<path d="M7 3C4.8 3 3 4.8 3 7c0 2.2.8 3.6 1.3 5.2.6 2 .9 4.2 1.2 6.2.3 1.8 1.4 2.6 2.4 2.6 1.4 0 1.7-2.4 2.1-4.1C10.3 14.6 10.9 13.5 12 13.5s1.7 1.1 2 2.4c.4 1.7.7 4.1 2.1 4.1 1 0 2.1-.8 2.4-2.6.3-2 .6-4.2 1.2-6.2C20.2 10.6 21 9.2 21 7c0-2.2-1.8-4-4-4-1.6 0-2.8.8-5 .8S8.6 3 7 3Z"/>',
    'الأسنان',
  ),
  'brain': (
    '<path d="M12 5a3 3 0 0 0-5.9 1A3 3 0 0 0 4 12a3 3 0 0 0 2 5.6A3 3 0 0 0 12 19Z"/>'
        '<path d="M12 5a3 3 0 0 1 5.9 1A3 3 0 0 1 20 12a3 3 0 0 1-2 5.6A3 3 0 0 1 12 19"/>',
    'الأعصاب',
  ),
  'child': (
    '<circle cx="12" cy="12" r="10"/><path d="M8 14s1.5 2 4 2 4-2 4-2"/><path d="M9 9h.01M15 9h.01"/>',
    'الأطفال',
  ),
  'eye': (
    '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/>',
    'العيون',
  ),
  'bone': (
    '<path d="M17 3a2.5 2.5 0 0 0-3.5 3.2L7.2 13.5A2.5 2.5 0 1 0 10.5 17l6.3-6.3A2.5 2.5 0 1 0 21 7.5 2.5 2.5 0 0 0 17 3Z"/>',
    'العظام',
  ),
  'skin': (
    '<path d="M12 2.7S5.5 10 5.5 14.5a6.5 6.5 0 0 0 13 0C18.5 10 12 2.7 12 2.7Z"/>',
    'الجلدية',
  ),
  'lungs': (
    '<path d="M12 3v7"/><path d="M9 6c-2.5.5-4.5 3-4.5 7.5 0 2.5 1 4.5 2.5 4.5 1.5 0 2-1.5 3-2.5V7"/>'
        '<path d="M15 6c2.5.5 4.5 3 4.5 7.5 0 2.5-1 4.5-2.5 4.5-1.5 0-2-1.5-3-2.5V7"/>',
    'الصدر',
  ),
  'general': (
    '<circle cx="12" cy="12" r="10"/><path d="M12 8v8M8 12h8"/>',
    'عام',
  ),
};

/// Draws a department's outline icon. Unknown or missing keys get the general icon.
class DeptIcon extends StatelessWidget {
  const DeptIcon(
    this.iconKey, {
    super.key,
    this.size = 24,
    this.color = const Color(0xFF115E59),
  });

  final String? iconKey;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final body = (departmentIcons[iconKey] ?? departmentIcons['general']!).$1;
    final hex = (color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    final svg =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
        'stroke="#$hex" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">'
        '$body</svg>';
    return SvgPicture.string(svg, width: size, height: size);
  }
}
