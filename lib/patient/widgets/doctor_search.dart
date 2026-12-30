import 'package:flutter/material.dart';

import '../../shared/arabic_text.dart';
import '../area/patient_area.dart';
import 'app_icon.dart';
import 'catalog.dart';
import 'doctor_card.dart';
import 'doctor_details_card.dart';
import 'soft_ui.dart';

/// Doctors of approved clinics that match a search and, optionally, a department.
/// [detailed] shows the larger card with the price and the booking button.
class DoctorSearch extends StatelessWidget {
  const DoctorSearch({
    super.key,
    this.query = '',
    this.departmentId,
    this.limit,
    this.detailed = false,
  });

  final String query;
  final String? departmentId;
  final int? limit;
  final bool detailed;

  @override
  Widget build(BuildContext context) => CatalogBuilder(builder: _list);

  Widget _list(Catalog catalog) {
    final ids = matchingDoctors(catalog, query: query, departmentId: departmentId);
    if (ids.isEmpty) {
      final area = PatientArea.current.value;
      return EmptyState(
        icon: AppIcons.doctor,
        text: area == null ? 'لا يوجد أطباء مطابقون' : 'لا يوجد أطباء مطابقون في $area',
      );
    }
    return Column(
      children: [
        for (final id in ids.take(limit ?? ids.length))
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _card(catalog, id, catalog.doctors[id]!),
          ),
      ],
    );
  }

  Widget _card(Catalog catalog, String id, Data doctor) {
    final clinic = catalog.clinics[doctor['clinicId']]!;
    final department = catalog.departmentOf(doctor);
    return detailed
        ? DoctorDetailsCard(doctorId: id, data: doctor, clinic: clinic, department: department)
        : DoctorCard(
            doctorId: id,
            data: doctor,
            clinic: clinic,
            department: department,
            showClinic: true,
          );
  }
}

/// Ids of the doctors to show. A doctor of an unapproved clinic is never listed.
List<String> matchingDoctors(Catalog catalog, {String query = '', String? departmentId}) {
  return [
    for (final MapEntry(key: id, value: doctor) in catalog.doctors.entries)
      if (catalog.clinics[doctor['clinicId']] case final clinic?)
        if (departmentId == null || doctor['departmentId'] == departmentId)
          if (searchable([
            doctor['name'],
            catalog.departmentOf(doctor),
            clinic['name'],
            clinic['area'],
            clinic['address'],
          ].join(' ')).contains(searchable(query)))
            id,
  ];
}
