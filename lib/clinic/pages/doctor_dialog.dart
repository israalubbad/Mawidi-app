import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../shared/department_icons.dart';
import 'doctor_hours.dart';

/// Dialog to add a doctor: name, department, fee, slot length, and weekly hours.
/// Returns the new doctor's fields, or null when cancelled.
Future<Map<String, dynamic>?> showDoctorDialog(
  BuildContext context,
  String clinicId,
) async {
  // Departments come from the admin catalog, shared by all clinics.
  final departments = await FirebaseFirestore.instance
      .collection('departments')
      .orderBy('name')
      .get();
  if (!context.mounted) return null;
  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (context) => _DoctorDialog(
      clinicId: clinicId,
      departments: [
        for (final d in departments.docs)
          (d.id, d.data()['name'] as String? ?? '', d.data()['icon'] as String?),
      ],
    ),
  );
}

class _DoctorDialog extends StatefulWidget {
  const _DoctorDialog({required this.clinicId, required this.departments});

  final String clinicId;
  final List<(String, String, String?)> departments;

  @override
  State<_DoctorDialog> createState() => _DoctorDialogState();
}

class _DoctorDialogState extends State<_DoctorDialog> {
  final _name = TextEditingController();
  final _price = TextEditingController(text: '0');
  final _slot = TextEditingController(text: '30');
  String? _departmentId;
  Map<String, String> _hours = {};
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _slot.dispose();
    super.dispose();
  }

  void _save() {
    final price = int.tryParse(_price.text.trim());
    final slot = int.tryParse(_slot.text.trim());
    final name = _name.text.trim();
    if (name.isEmpty) return _fail('اكتبي اسم الطبيب');
    if (_departmentId == null) return _fail('اختاري القسم');
    if (price == null || price < 0) return _fail('السعر لازم يكون رقم صحيح');
    if (slot == null || slot < 5 || slot > 240) {
      return _fail('مدة الموعد بين 5 و 240 دقيقة');
    }
    if (_hours.isEmpty) return _fail('حددي يوم دوام واحد على الأقل');
    if (!_hours.values.every(isValidRange)) {
      return _fail('الدوام لازم يكون بهالشكل 09:00-13:00');
    }
    Navigator.pop(context, {
      'clinicId': widget.clinicId,
      'departmentId': _departmentId,
      'name': name,
      'about': '',
      'photo': '',
      'price': price,
      'slotMinutes': slot,
      'hours': _hours,
    });
  }

  void _fail(String message) => setState(() => _error = message);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('طبيب جديد'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'اسم الطبيب'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _departmentId,
                decoration: const InputDecoration(labelText: 'القسم'),
                items: [
                  for (final (id, name, icon) in widget.departments)
                    DropdownMenuItem(
                      value: id,
                      child: Row(
                        children: [
                          Icon(departmentIcon(icon), size: 18),
                          const SizedBox(width: 8),
                          Text(name),
                        ],
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _departmentId = v),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _price,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'السعر'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _slot,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'مدة الموعد (دقيقة)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'أيام وساعات الدوام',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              HoursEditor(
                hours: _hours,
                onChanged: (h) => _hours = h,
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _save, child: const Text('حفظ')),
      ],
    );
  }
}
