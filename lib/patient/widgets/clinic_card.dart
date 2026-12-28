import 'package:flutter/material.dart';

import '../pages/clinic_page.dart';
import 'app_icon.dart';
import 'photo_avatar.dart';
import 'soft_ui.dart';

/// A clinic in the list: photo, name, specialties, and address. Tap opens its page.
class ClinicCard extends StatelessWidget {
  const ClinicCard({
    super.key,
    required this.clinicId,
    required this.data,
    this.departments = const [],
  });

  final String clinicId;
  final Map<String, dynamic> data;

  /// Names of the departments this clinic has doctors in.
  final List<String> departments;

  @override
  Widget build(BuildContext context) {
    final name = data['name'] as String? ?? '';
    return SoftCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ClinicPage(clinicId: clinicId, clinicName: name)),
      ),
      child: Row(
        children: [
          PhotoAvatar(photo: data['photo'] as String? ?? '', size: 62, icon: AppIcons.clinic),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                if (departments.isNotEmpty)
                  Text(
                    departments.join('، '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: kMuted, fontSize: 13, height: 1.7),
                  ),
                IconLine(AppIcons.pin, '${data['area'] ?? ''}، ${data['address'] ?? ''}'),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const AppIcon(AppIcons.forward, size: 18, stroke: 2.2),
        ],
      ),
    );
  }
}
