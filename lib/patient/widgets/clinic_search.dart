import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../shared/arabic_text.dart';
import 'app_icon.dart';
import 'clinic_card.dart';
import 'soft_ui.dart';

typedef _Snap = QuerySnapshot<Map<String, dynamic>>;

/// Approved clinics that match a search and, optionally, a department.
/// The search covers the clinic's name, area, address, doctors, and departments.
/// It lays out as a plain column, so the page around it does the scrolling.
class ClinicSearch extends StatefulWidget {
  const ClinicSearch({super.key, this.query = '', this.departmentId});

  final String query;
  final String? departmentId;

  @override
  State<ClinicSearch> createState() => _ClinicSearchState();
}

class _ClinicSearchState extends State<ClinicSearch> {
  final _clinics = FirebaseFirestore.instance
      .collection('clinics')
      .where('status', isEqualTo: 'approved')
      .snapshots();
  final _doctors = FirebaseFirestore.instance.collection('doctors').snapshots();
  final _departments = FirebaseFirestore.instance.collection('departments').snapshots();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<_Snap>(
      stream: _clinics,
      builder: (context, clinics) => StreamBuilder<_Snap>(
        stream: _doctors,
        builder: (context, doctors) => StreamBuilder<_Snap>(
          stream: _departments,
          builder: (context, departments) {
            final all = [clinics, doctors, departments];
            if (all.any((s) => s.hasError)) {
              return const EmptyState(
                icon: AppIcons.clinic,
                text: 'تعذّر تحميل العيادات. تأكد من الاتصال بالإنترنت',
              );
            }
            if (all.any((s) => !s.hasData)) {
              return const Center(child: CircularProgressIndicator());
            }
            return _list(clinics.data!, doctors.data!, departments.data!);
          },
        ),
      ),
    );
  }

  Widget _list(_Snap clinics, _Snap doctors, _Snap departments) {
    final names = {
      for (final d in departments.docs) d.id: d.data()['name'] as String? ?? '',
    };
    final query = searchable(widget.query);
    final cards = <Widget>[];
    for (final clinic in clinics.docs) {
      final data = clinic.data();
      final staff = [
        for (final d in doctors.docs)
          if (d.data()['clinicId'] == clinic.id) d.data(),
      ];
      final ids = {for (final d in staff) d['departmentId']};
      if (widget.departmentId != null && !ids.contains(widget.departmentId)) continue;
      final specialties = [for (final id in ids) ?names[id]];
      final text = [
        data['name'],
        data['area'],
        data['address'],
        for (final d in staff) d['name'],
        ...specialties,
      ].join(' ');
      if (!searchable(text).contains(query)) continue;
      cards.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: ClinicCard(clinicId: clinic.id, data: data, departments: specialties),
        ),
      );
    }
    if (cards.isEmpty) {
      return const EmptyState(icon: AppIcons.search, text: 'لا توجد عيادات مطابقة');
    }
    return Column(children: cards);
  }
}
