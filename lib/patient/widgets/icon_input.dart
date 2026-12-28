import 'package:flutter/material.dart';

import 'app_icon.dart';

/// Field decoration with one of the app's icons at the start.
InputDecoration iconInput(String label, AppIcons icon, {String? hint}) => InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: AppIcon(icon, size: 20),
      ),
      prefixIconConstraints: const BoxConstraints(minHeight: 52),
    );
