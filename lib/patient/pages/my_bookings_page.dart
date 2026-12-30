import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../booking/booking_service.dart';
import '../widgets/app_icon.dart';
import '../widgets/booking_card.dart';
import '../widgets/patient_bar.dart';
import '../widgets/soft_ui.dart';

typedef _Doc = QueryDocumentSnapshot<Map<String, dynamic>>;

/// The patient's appointments: upcoming ones first, then past and cancelled ones.
class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key, required this.uid, required this.onBrowse});

  final String uid;

  /// Opens the clinics tab, for a patient with no appointments yet.
  final VoidCallback onBrowse;

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  late final _bookings = BookingService.bookingsOf(widget.uid);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PatientTopBar(title: 'مواعيدي'),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: _bookings,
            builder: (context, snap) {
              if (snap.hasError) {
                return const EmptyState(
                  icon: AppIcons.calendar,
                  text: 'تعذّر تحميل مواعيدك. تأكد من الاتصال بالإنترنت',
                );
              }
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              return _lists(snap.data!.docs);
            },
          ),
        ),
      ],
    );
  }

  Widget _lists(List<_Doc> docs) {
    if (docs.isEmpty) {
      return Center(
        child: EmptyState(
          icon: AppIcons.calendar,
          text: 'لا توجد مواعيد بعد.\nمواعيدك المحجوزة ستظهر هنا',
          action: FilledButton(onPressed: widget.onBrowse, child: const Text('تصفّح العيادات')),
        ),
      );
    }
    DateTime start(_Doc d) => BookingService.startOf(d.data());
    final next = docs.where((d) => BookingService.isUpcoming(d.data())).toList()
      ..sort((a, b) => start(a).compareTo(start(b)));
    final rest = docs.where((d) => !BookingService.isUpcoming(d.data())).toList()
      ..sort((a, b) => start(b).compareTo(start(a)));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        const SectionTitle('المواعيد القادمة'),
        if (next.isEmpty)
          const Text('لا توجد مواعيد قادمة', style: TextStyle(color: kMuted)),
        for (final d in next) BookingCard(data: d.data(), onCancel: () => _cancel(d)),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: 8),
          const SectionTitle('السابقة والملغاة'),
          for (final d in rest) BookingCard(data: d.data()),
        ],
      ],
    );
  }

  Future<void> _cancel(_Doc doc) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('إلغاء الموعد؟'),
        content: const Text('سيصبح هذا الوقت متاحًا لغيرك، ولا يمكن التراجع عن الإلغاء.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('رجوع')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB42318)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('إلغاء الموعد'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await BookingService.cancel(doc);
      messenger.showSnackBar(const SnackBar(content: Text('تم إلغاء الموعد')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('تعذّر إلغاء الموعد. تأكد من الإنترنت وحاول مرة أخرى')),
      );
    }
  }
}
