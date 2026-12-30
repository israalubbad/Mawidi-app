import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// A thin bar shown while the pages use saved data because there is no internet.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key});

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  late final StreamSubscription<bool> _source;
  Timer? _delay;
  bool _offline = false;

  @override
  void initState() {
    super.initState();
    // Firestore marks what it shows as "from cache" until the server answers.
    _source = FirebaseFirestore.instance
        .collection('departments')
        .limit(1)
        .snapshots(includeMetadataChanges: true)
        .map((s) => s.metadata.isFromCache)
        .listen(_update, onError: (_) {});
  }

  /// Saved data always comes first, so wait a little before calling it offline.
  void _update(bool fromCache) {
    _delay?.cancel();
    if (fromCache) {
      _delay = Timer(const Duration(seconds: 3), () => setState(() => _offline = true));
    } else if (_offline) {
      setState(() => _offline = false);
    }
  }

  @override
  void dispose() {
    _delay?.cancel();
    _source.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _offline ? const OfflineBar() : const SizedBox.shrink();
}

/// The bar itself.
class OfflineBar extends StatelessWidget {
  const OfflineBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFFF4D6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: const Text(
        'لا يوجد اتصال بالإنترنت. تظهر آخر بيانات محفوظة',
        textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF6B4E00), fontSize: 13),
      ),
    );
  }
}
