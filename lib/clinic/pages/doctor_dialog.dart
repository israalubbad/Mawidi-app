import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../shared/department_icons.dart';
import '../widgets/doctor_photo_picker.dart';
import 'doctor_hours.dart';

/// Dialog to add or edit a doctor: photo, name, department, fee, slot length, and hours.
/// [existing] is the doctor's current data when editing. Returns the form data, or null.
Future<Map<String, dynamic>?> showDoctorDialog(
  BuildContext context,
  String clinicId, {
  Map<String, dynamic>? existing,
}) async {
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
      existing: existing,
      departments: [
        for (final d in departments.docs)
          (d.id, d.data()['name'] as String? ?? '', d.data()['icon'] as String?),
      ],
    ),
  );
}

class _DoctorDialog extends StatefulWidget {
  const _DoctorDialog({
    required this.clinicId,
    required this.departments,
    this.existing,
  });

  final String clinicId;
  final Map<String, dynamic>? existing;
  final List<(String, String, String?)> departments;

  @override
  State<_DoctorDialog> createState() => _DoctorDialogState();
}

class _DoctorDialogState extends State<_DoctorDialog> {
  late final _name = TextEditingController(text: widget.existing?['name'] as String?);
  late final _about = TextEditingController(text: widget.existing?['about'] as String?);
  late final _price = TextEditingController(text: '${widget.existing?['price'] ?? 0}');
  late final _slot = TextEditingController(text: '${widget.existing?['slotMinutes'] ?? 30}');
  late String? _departmentId = widget.existing?['departmentId'] as String?;
  late String _photo = widget.existing?['photo'] as String? ?? '';
  late Map<String, String> _hours = {
    for (final e in (widget.existing?['hours'] as Map? ?? {}).entries)
      '${e.key}': '${e.value}',
  };
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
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
    if (!_hours.values.every(isOrderedRange)) {
      return _fail('وقت النهاية لازم يكون بعد وقت البداية');
    }
    Navigator.pop(context, {
      'clinicId': widget.clinicId,
      'departmentId': _departmentId,
      'name': name,
      'about': _about.text.trim(),
      'photo': _photo,
      'price': price,
      'slotMinutes': slot,
      'hours': _hours,
    });
  }

  void _fail(String message) => setState(() => _error = message);

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? type,
    int lines = 1,
    int? max,
  }) {
    return TextField(
      controller: controller,
      keyboardType: type,
      maxLines: lines,
      maxLength: max,
      decoration: InputDecoration(labelText: label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return AlertDialog(
      backgroundColor: Colors.white,
      title: Text(editing ? 'تعديل الطبيب' : 'طبيب جديد'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DoctorPhotoPicker(
                photo: _photo,
                onChanged: (url) => setState(() => _photo = url),
              ),
              const SizedBox(height: 16),
              _field(_name, 'اسم الطبيب'),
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
                          DeptIcon(icon, size: 18),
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
                    child: _field(_price, 'السعر', type: TextInputType.number),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _field(_slot, 'مدة الموعد (دقيقة)', type: TextInputType.number),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _field(_about, 'نبذة للمريض: الخبرة والشهادات (اختياري)', lines: 3, max: 1000),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'أيام وساعات الدوام',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 4),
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
