import 'package:flutter/material.dart';

import '../widgets/clinic_search.dart';
import '../widgets/department_grid.dart';
import '../widgets/next_booking.dart';
import '../widgets/patient_bar.dart';
import '../widgets/soft_ui.dart';
import 'departments_page.dart';

/// Patient home: a search box, the next appointment, the first departments,
/// and the available clinics. While the patient types, only results show.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.uid, required this.onOpenTab});

  final String uid;
  final ValueChanged<int> onOpenTab;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final searching = _query.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PatientTopBar(
          title: 'موعدي',
          subtitle: 'احجز موعدك الطبي بثقة وفي دقائق',
          bottom: PatientSearchField(onChanged: (v) => setState(() => _query = v)),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              if (!searching) ...[
                NextBooking(uid: widget.uid, onTap: () => widget.onOpenTab(2)),
                SectionTitle(
                  'التخصصات الطبية',
                  action: 'عرض الكل',
                  onAction: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const DepartmentsPage()),
                  ),
                ),
                const SizedBox(height: 4),
                const DepartmentGrid(limit: 4, onOpen: openDepartment),
                const SizedBox(height: 16),
              ],
              SectionTitle(
                searching ? 'نتائج البحث' : 'العيادات المتاحة',
                action: searching ? null : 'المزيد',
                onAction: () => widget.onOpenTab(1),
              ),
              const SizedBox(height: 4),
              ClinicSearch(query: _query),
            ],
          ),
        ),
      ],
    );
  }
}
