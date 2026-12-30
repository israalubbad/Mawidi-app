import 'package:flutter/material.dart';

import '../area/area_button.dart';
import '../widgets/clinic_search.dart';
import '../widgets/doctor_search.dart';
import '../widgets/mode_switch.dart';
import '../widgets/patient_bar.dart';

/// All clinics or all doctors, with one search box. No sign-in is needed.
class ClinicsPage extends StatefulWidget {
  const ClinicsPage({super.key});

  @override
  State<ClinicsPage> createState() => _ClinicsPageState();
}

class _ClinicsPageState extends State<ClinicsPage> {
  String _query = '';
  int _mode = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PatientTopBar(
          title: 'العيادات والأطباء',
          action: const AreaButton(),
          bottom: PatientSearchField(onChanged: (v) => setState(() => _query = v)),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              ModeSwitch(
                labels: const ['العيادات', 'الأطباء'],
                index: _mode,
                onChanged: (mode) => setState(() => _mode = mode),
              ),
              const SizedBox(height: 18),
              if (_mode == 0)
                ClinicSearch(query: _query)
              else
                DoctorSearch(query: _query, detailed: true),
            ],
          ),
        ),
      ],
    );
  }
}
