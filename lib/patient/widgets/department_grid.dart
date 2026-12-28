import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';
import '../../shared/department_icons.dart';
import 'soft_ui.dart';

/// Medical departments from the admin-managed list. [limit] caps how many show.
class DepartmentGrid extends StatelessWidget {
  const DepartmentGrid({super.key, required this.onOpen, this.limit});

  final void Function(BuildContext context, String id, String name) onOpen;
  final int? limit;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('departments').orderBy('name').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('تعذّر تحميل التخصصات');
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Text('لا توجد تخصصات بعد');
        return GridView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 78,
          ),
          children: [
            for (final d in docs.take(limit ?? docs.length))
              _DepartmentCard(
                name: d.data()['name'] as String? ?? '',
                icon: d.data()['icon'] as String? ?? '',
                onTap: () => onOpen(context, d.id, d.data()['name'] as String? ?? ''),
              ),
          ],
        );
      },
    );
  }
}

class _DepartmentCard extends StatelessWidget {
  const _DepartmentCard({required this.name, required this.icon, required this.onTap});

  final String name;
  final String icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: kMint, borderRadius: BorderRadius.circular(15)),
            child: Center(child: DeptIcon(icon, size: 24, color: kTeal)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
