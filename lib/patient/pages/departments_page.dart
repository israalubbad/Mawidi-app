import 'package:flutter/material.dart';

import '../area/area_button.dart';
import '../widgets/department_grid.dart';
import '../widgets/doctor_search.dart';
import '../widgets/patient_bar.dart';

/// Opens the doctors of one department.
void openDepartment(BuildContext context, String id, String name) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => _Page(
        title: name,
        action: const AreaButton(),
        child: DoctorSearch(departmentId: id, detailed: true),
      ),
    ),
  );
}

/// All medical departments.
class DepartmentsPage extends StatelessWidget {
  const DepartmentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _Page(title: 'التخصصات الطبية', child: DepartmentGrid(onOpen: openDepartment));
  }
}

/// A scrolling page with the teal bar and a back button.
class _Page extends StatelessWidget {
  const _Page({required this.title, this.action, required this.child});

  final String title;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PatientTopBar(title: title, onBack: () => Navigator.pop(context), action: action),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [child],
            ),
          ),
        ],
      ),
    );
  }
}
