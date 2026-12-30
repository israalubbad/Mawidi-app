import 'package:flutter/material.dart';

import 'app_icon.dart';
import 'patient_header.dart';

/// Top bar for patient pages: optional back button, title, and subtitle.
/// The optional [action] sits beside the title, like the area button.
/// The optional [bottom] sits under the title, like a search box.
class PatientTopBar extends StatelessWidget {
  const PatientTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.action,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? action;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle ?? '';
    return PatientHeader(
      // Leave room for the phone's status bar.
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 20, 20, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (onBack != null) ...[
                IconButton(
                  tooltip: 'رجوع',
                  onPressed: onBack,
                  icon: const AppIcon(AppIcons.back, color: Colors.white, stroke: 2),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white24,
                    fixedSize: const Size(44, 44),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: const TextStyle(color: Color(0xFFCDE9E5), fontSize: 14, height: 1.7),
                      ),
                  ],
                ),
              ),
              if (action != null) ...[const SizedBox(width: 12), action!],
            ],
          ),
          if (bottom != null) ...[const SizedBox(height: 16), bottom!],
        ],
      ),
    );
  }
}

/// White search box that sits inside the teal bar.
class PatientSearchField extends StatelessWidget {
  const PatientSearchField({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'ابحث عن طبيب، عيادة، منطقة، أو تخصص',
        hintStyle: const TextStyle(fontSize: 14),
        prefixIcon: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: AppIcon(AppIcons.search, size: 20),
        ),
        prefixIconConstraints: const BoxConstraints(minHeight: 54),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
