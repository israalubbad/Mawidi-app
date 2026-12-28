import 'package:flutter/material.dart';

import '../widgets/clinic_search.dart';
import '../widgets/patient_bar.dart';

/// All approved clinics with a search box. No sign-in is needed.
class ClinicsPage extends StatefulWidget {
  const ClinicsPage({super.key});

  @override
  State<ClinicsPage> createState() => _ClinicsPageState();
}

class _ClinicsPageState extends State<ClinicsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PatientTopBar(
          title: 'العيادات',
          bottom: PatientSearchField(onChanged: (v) => setState(() => _query = v)),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [ClinicSearch(query: _query)],
          ),
        ),
      ],
    );
  }
}
