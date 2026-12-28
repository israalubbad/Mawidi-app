import 'package:flutter/material.dart';

import '../widgets/app_icon.dart';
import '../widgets/patient_bar.dart';
import '../widgets/soft_ui.dart';
import 'booking_form_page.dart';
import 'booking_service.dart';
import 'booking_widgets.dart';
import 'slot_math.dart';

/// Booking step one: pick a day, then a free time.
class BookingPage extends StatefulWidget {
  const BookingPage({
    super.key,
    required this.doctorId,
    required this.doctor,
    required this.clinic,
  });

  final String doctorId;
  final Map<String, dynamic> doctor;
  final Map<String, dynamic> clinic;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  late final Map<String, String> _hours = hoursOf(widget.doctor);
  late final int _minutes = widget.doctor['slotMinutes'] as int? ?? 30;
  // Only days that still have a time left, so today is skipped once it is over.
  late final List<DateTime> _days = [
    for (final day in workingDays(_hours, DateTime.now()))
      if (slotsOn(_hours, day, _minutes, DateTime.now()).isNotEmpty) day,
  ];
  late final Stream<Set<int>> _busy = BookingService.busyStarts(widget.doctorId);
  late DateTime? _day = _days.isEmpty ? null : _days.first;
  DateTime? _slot;

  @override
  Widget build(BuildContext context) {
    final slot = _slot;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PatientTopBar(
            title: 'اختر الموعد',
            subtitle: widget.doctor['name'] as String?,
            onBack: () => Navigator.pop(context),
          ),
          Expanded(
            child: _day == null
                ? const Center(
                    child: EmptyState(icon: AppIcons.calendar, text: 'لا توجد مواعيد متاحة حاليًا'),
                  )
                : _picker(),
          ),
          ActionBar(
            text: slot == null ? 'اختر وقتًا متاحًا' : '${dateLabel(slot)}\n${timeLabel(slot)}',
            button: 'متابعة الحجز',
            onPressed: slot == null ? null : () => _next(slot),
          ),
        ],
      ),
    );
  }

  Widget _picker() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        const SectionTitle('اختر اليوم'),
        SizedBox(
          height: 94,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _days.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) => DayChip(
              day: _days[i],
              selected: _days[i] == _day,
              onTap: () => setState(() {
                _day = _days[i];
                _slot = null;
              }),
            ),
          ),
        ),
        const SizedBox(height: 16),
        StreamBuilder<Set<int>>(
          stream: _busy,
          builder: (context, snap) {
            if (snap.hasError) {
              return const EmptyState(
                icon: AppIcons.clock,
                text: 'تعذّر تحميل المواعيد. تأكد من الاتصال بالإنترنت',
              );
            }
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            return SlotGrid(
              slots: slotsOn(_hours, _day!, _minutes, DateTime.now()),
              busy: snap.data!,
              selected: _slot,
              onPick: (s) => setState(() => _slot = s),
            );
          },
        ),
      ],
    );
  }

  Future<void> _next(DateTime slot) async {
    final booked = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BookingFormPage(
          doctorId: widget.doctorId,
          doctor: widget.doctor,
          clinic: widget.clinic,
          start: slot,
        ),
      ),
    );
    // The time is taken now, so clear it for another booking.
    if (booked == true && mounted) setState(() => _slot = null);
  }
}
