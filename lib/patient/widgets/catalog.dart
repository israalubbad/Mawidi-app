import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../area/patient_area.dart';
import 'app_icon.dart';
import 'soft_ui.dart';

typedef Data = Map<String, dynamic>;
typedef _Snap = QuerySnapshot<Data>;

/// Approved clinics, all doctors, and department names, each by document id.
class Catalog {
  const Catalog({required this.clinics, required this.doctors, required this.departments});

  final Map<String, Data> clinics;
  final Map<String, Data> doctors;
  final Map<String, String> departments;

  /// The same catalog with only the clinics in [area], or all of them when null.
  /// Doctors of the other clinics are then left out of every list too.
  Catalog inArea(String? area) => Catalog(
        clinics: {
          for (final MapEntry(key: id, value: clinic) in clinics.entries)
            if (area == null || clinic['area'] == area) id: clinic,
        },
        doctors: doctors,
        departments: departments,
      );

  String departmentOf(Data doctor) => departments[doctor['departmentId']] ?? '';
}

/// Loads the catalog live for the patient's area, and shows loading and error states.
class CatalogBuilder extends StatefulWidget {
  const CatalogBuilder({super.key, required this.builder});

  final Widget Function(Catalog catalog) builder;

  @override
  State<CatalogBuilder> createState() => _CatalogBuilderState();
}

class _CatalogBuilderState extends State<CatalogBuilder> {
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  final _clinics = _db.collection('clinics').where('status', isEqualTo: 'approved').snapshots();
  final _doctors = _db.collection('doctors').snapshots();
  final _departments = _db.collection('departments').snapshots();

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
                text: 'تعذّر التحميل. تأكد من الاتصال بالإنترنت',
              );
            }
            if (all.any((s) => !s.hasData)) {
              return const Center(child: CircularProgressIndicator());
            }
            final catalog = Catalog(
              clinics: {for (final d in clinics.data!.docs) d.id: d.data()},
              doctors: {for (final d in doctors.data!.docs) d.id: d.data()},
              departments: {
                for (final d in departments.data!.docs) d.id: d.data()['name'] as String? ?? '',
              },
            );
            return ValueListenableBuilder(
              valueListenable: PatientArea.current,
              builder: (context, area, _) => widget.builder(catalog.inArea(area)),
            );
          },
        ),
      ),
    );
  }
}
