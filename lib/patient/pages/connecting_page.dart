import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../widgets/app_icon.dart';
import '../widgets/soft_ui.dart';

/// Shown for a moment on the first launch. It opens a hidden guest account, so
/// the patient never sees a sign-in wall. Offline, it offers to try again.
class ConnectingPage extends StatefulWidget {
  const ConnectingPage({super.key});

  @override
  State<ConnectingPage> createState() => _ConnectingPageState();
}

class _ConnectingPageState extends State<ConnectingPage> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _connect();
  }

  Future<void> _connect() async {
    try {
      // Wait for the saved account to load before making a new one.
      final saved = await FirebaseAuth.instance.authStateChanges().first;
      if (saved == null) await FirebaseAuth.instance.signInAnonymously();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: _failed
            ? EmptyState(
                icon: AppIcons.clinic,
                text: 'تعذّر الاتصال. تأكد من الإنترنت ثم حاول مرة أخرى',
                action: FilledButton(
                  onPressed: () {
                    setState(() => _failed = false);
                    _connect();
                  },
                  child: const Text('إعادة المحاولة'),
                ),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
