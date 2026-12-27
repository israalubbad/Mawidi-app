import 'package:flutter/material.dart';

/// Icons an admin can pick for a department. The key is saved in Firestore.
const departmentIcons = <String, (IconData, String)>{
  'heart': (Icons.favorite_border, 'القلب'),
  'internal': (Icons.monitor_heart_outlined, 'الباطنية'),
  'tooth': (Icons.healing_outlined, 'الأسنان'),
  'brain': (Icons.psychology_outlined, 'الأعصاب'),
  'child': (Icons.child_care, 'الأطفال'),
  'eye': (Icons.visibility_outlined, 'العيون'),
  'bone': (Icons.accessibility_new, 'العظام'),
  'skin': (Icons.face_retouching_natural_outlined, 'الجلدية'),
  'lungs': (Icons.air, 'الصدر'),
  'general': (Icons.local_hospital_outlined, 'عام'),
};

/// Icon for a stored key. Unknown or missing keys get the general icon.
IconData departmentIcon(String? key) =>
    departmentIcons[key]?.$1 ?? Icons.local_hospital_outlined;
