import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../shared/areas.dart';
import '../widgets/doctor_photo_picker.dart';
import 'doctor_hours.dart';

/// Clinic details form: name, type, area, address, phone, photo, and opening hours.
/// It sits inside the settings page, so it has no scaffold of its own.
class ClinicProfileForm extends StatefulWidget {
  const ClinicProfileForm({super.key, required this.uid});

  final String uid;

  @override
  State<ClinicProfileForm> createState() => _ClinicProfileFormState();
}

class _ClinicProfileFormState extends State<ClinicProfileForm> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  String _kind = 'group';
  String? _area;
  String _photo = '';
  Map<String, String> _hours = {};
  bool _loading = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final snap =
        await FirebaseFirestore.instance.collection('clinics').doc(widget.uid).get();
    final d = snap.data() ?? {};
    _name.text = d['name'] as String? ?? '';
    // An area typed before the list existed must be chosen again.
    if (kAreas.contains(d['area'])) _area = d['area'] as String;
    _address.text = d['address'] as String? ?? '';
    _phone.text = d['phone'] as String? ?? '';
    _kind = d['kind'] as String? ?? 'group';
    _photo = d['photo'] as String? ?? '';
    _hours = {
      for (final e in (d['hours'] as Map? ?? {}).entries) '${e.key}': '${e.value}',
    };
    if (mounted) setState(() => _loading = false);
  }

  /// Checks the form, then saves. Status is not touched, so admins still control it.
  Future<void> _save() async {
    final name = _name.text.trim();
    final address = _address.text.trim();
    final phone = _phone.text.trim();
    if (name.isEmpty) return _fail('اكتبي اسم العيادة');
    if (_area == null) return _fail('اختاري المنطقة');
    if (address.isEmpty) return _fail('اكتبي العنوان');
    if (!RegExp(r'^05[0-9]{8}$').hasMatch(phone)) {
      return _fail('الهاتف لازم يبدأ بـ 05 ويكون 10 أرقام');
    }
    if (!_hours.values.every(isOrderedRange)) {
      return _fail('وقت الإغلاق لازم يكون بعد وقت الفتح');
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await FirebaseFirestore.instance.collection('clinics').doc(widget.uid).set({
        'kind': _kind,
        'name': name,
        'area': _area,
        'address': address,
        'phone': phone,
        'photo': _photo,
        'hours': _hours,
      }, SetOptions(merge: true));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم حفظ معلومات العيادة')),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'ما قدرنا نحفظ: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _fail(String message) => setState(() => _error = message);

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: DoctorPhotoPicker(
                photo: _photo,
                onChanged: (url) => setState(() => _photo = url),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'اسم العيادة'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _kind,
                decoration: const InputDecoration(labelText: 'نوع العيادة'),
                items: const [
                  DropdownMenuItem(value: 'group', child: Text('أكثر من طبيب')),
                  DropdownMenuItem(value: 'solo', child: Text('طبيب واحد')),
                ],
                onChanged: (v) => setState(() => _kind = v ?? 'group'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                initialValue: _area,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'المنطقة'),
                items: [
                  for (final area in kAreas) DropdownMenuItem(value: area, child: Text(area)),
                ],
                onChanged: (v) => setState(() => _area = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _address,
                decoration: const InputDecoration(labelText: 'العنوان بالتفصيل'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'رقم الهاتف'),
        ),
        const SizedBox(height: 24),
        Text('ساعات فتح العيادة', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        HoursEditor(hours: _hours, onChanged: (h) => _hours = h),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
        ],
        const SizedBox(height: 20),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'جاري الحفظ...' : 'حفظ المعلومات'),
          ),
        ),
      ],
    );
  }
}
