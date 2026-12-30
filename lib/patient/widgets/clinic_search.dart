import 'package:flutter/material.dart';

import '../../shared/arabic_text.dart';
import '../area/patient_area.dart';
import 'app_icon.dart';
import 'catalog.dart';
import 'clinic_card.dart';
import 'soft_ui.dart';

/// Approved clinics that match a search. The search covers the clinic's name,
/// area, address, doctors, and departments. The page around it does the scrolling.
class ClinicSearch extends StatelessWidget {
  const ClinicSearch({super.key, this.query = ''});

  final String query;

  @override
  Widget build(BuildContext context) => CatalogBuilder(builder: _list);

  Widget _list(Catalog catalog) {
    final cards = <Widget>[];
    for (final MapEntry(key: id, value: clinic) in catalog.clinics.entries) {
      final staff = catalog.doctors.values.where((d) => d['clinicId'] == id);
      final specialties = {for (final d in staff) catalog.departmentOf(d)}..remove('');
      final text = [
        clinic['name'],
        clinic['area'],
        clinic['address'],
        for (final d in staff) d['name'],
        ...specialties,
      ].join(' ');
      if (!searchable(text).contains(searchable(query))) continue;
      cards.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: ClinicCard(clinicId: id, data: clinic, departments: specialties.toList()),
        ),
      );
    }
    if (cards.isEmpty) {
      final area = PatientArea.current.value;
      return EmptyState(
        icon: AppIcons.search,
        text: area == null ? 'لا توجد عيادات مطابقة' : 'لا توجد عيادات مطابقة في $area',
      );
    }
    return Column(children: cards);
  }
}
