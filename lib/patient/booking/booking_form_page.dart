import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../shared/arabic_text.dart';
import '../../shared/fee.dart';
import '../push/push_messages.dart';
import '../widgets/icon_input.dart';
import '../widgets/app_icon.dart';
import '../widgets/patient_bar.dart';
import '../widgets/photo_avatar.dart';
import '../widgets/soft_ui.dart';
import 'booking_service.dart';
import 'booking_widgets.dart';
import 'slot_math.dart';
import 'ticket_page.dart';

/// Booking step two: the patient's name and phone, then confirm. No sign-in needed.
class BookingFormPage extends StatefulWidget {
  const BookingFormPage({
    super.key,
    required this.doctorId,
    required this.doctor,
    required this.clinic,
    required this.start,
  });

  final String doctorId;
  final Map<String, dynamic> doctor;
  final Map<String, dynamic> clinic;
  final DateTime start;

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fillLastContact();
  }

  /// Fills the fields from the last booking. Typing by hand always wins.
  Future<void> _fillLastContact() async {
    try {
      final last = await BookingService.lastContact();
      if (last == null || !mounted) return;
      if (_name.text.isEmpty) _name.text = last.$1;
      if (_phone.text.isEmpty) _phone.text = last.$2;
    } catch (_) {
      // Only a convenience: the patient can still type the details.
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final phone = latinDigits(_phone.text.trim());
    if (name.isEmpty) {
      setState(() => _error = 'اكتب الاسم الكامل');
      return;
    }
    if (!RegExp(r'^05[0-9]{8}$').hasMatch(phone)) {
      setState(() => _error = 'رقم الجوال يجب أن يبدأ بـ 05 ويتكون من 10 أرقام');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final code = await BookingService.book(
        doctorId: widget.doctorId,
        doctor: widget.doctor,
        clinic: widget.clinic,
        start: widget.start,
        name: name,
        phone: phone,
      );
      unawaited(PushMessages.enable());
      if (!mounted) return;
      Navigator.pushReplacement<void, bool>(
        context,
        result: true,
        MaterialPageRoute(
          builder: (_) => TicketPage(
            code: code,
            doctorName: widget.doctor['name'] as String? ?? '',
            clinicName: widget.clinic['name'] as String? ?? '',
            address: widget.clinic['address'] as String? ?? '',
            start: widget.start,
          ),
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.code == 'permission-denied'
          ? 'هذا الوقت لم يعد متاحًا. ارجع واختر وقتًا آخر'
          : 'تعذّر الحجز. تأكد من الإنترنت وحاول مرة أخرى');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PatientTopBar(title: 'تأكيد الحجز', onBack: () => Navigator.pop(context)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                SoftCard(
                  child: Row(
                    children: [
                      PhotoAvatar(photo: widget.doctor['photo'] as String? ?? '', size: 62),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.doctor['name'] as String? ?? '',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${widget.clinic['name']}',
                              style: const TextStyle(color: kMuted, fontSize: 13, height: 1.7),
                            ),
                          ],
                        ),
                      ),
                      Pill('السعر ${feeText(widget.doctor['price'])}'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const SectionTitle('بيانات المريض'),
                const SizedBox(height: 4),
                TextField(
                  controller: _name,
                  decoration: iconInput('الاسم الكامل', AppIcons.user),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: iconInput('رقم الجوال', AppIcons.phone, hint: '05xxxxxxxx'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Color(0xFFB42318))),
                ],
              ],
            ),
          ),
          ActionBar(
            text: '${dateLabel(widget.start)}\n${timeLabel(widget.start)}',
            button: _saving ? 'لحظة...' : 'تأكيد الحجز',
            onPressed: _saving ? null : _submit,
          ),
        ],
      ),
    );
  }
}
