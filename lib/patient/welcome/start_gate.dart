import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../pages/login_page.dart';
import '../patient_shell.dart';
import 'first_launch.dart';
import 'intro_page.dart';
import 'splash_view.dart';

enum _Step { loading, intro, login, app }

/// Decides what opens first. A new device sees the intro, then the sign-in page
/// (which can be skipped). After that the app always opens on the home page.
class StartGate extends StatefulWidget {
  const StartGate({super.key});

  @override
  State<StartGate> createState() => _StartGateState();
}

class _StartGateState extends State<StartGate> {
  _Step _step = _Step.loading;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    bool seen;
    try {
      seen = await FirstLaunch.introSeen();
    } catch (_) {
      // Blocked browser storage must not stop anyone from opening the app.
      seen = true;
    }
    if (mounted) setState(() => _step = seen ? _Step.app : _Step.intro);
  }

  void _introDone() {
    final signedIn = FirebaseAuth.instance.currentUser?.isAnonymous == false;
    setState(() => _step = signedIn ? _Step.app : _Step.login);
    if (signedIn) _remember();
  }

  void _openApp() {
    setState(() => _step = _Step.app);
    _remember();
  }

  Future<void> _remember() async {
    try {
      await FirstLaunch.markIntroSeen();
    } catch (_) {
      // The intro is shown again next time, which is harmless.
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: switch (_step) {
        _Step.loading => const SplashView(),
        _Step.intro => IntroPage(onDone: _introDone),
        _Step.login => LoginPage(onDone: _openApp),
        _Step.app => const PatientShell(),
      },
    );
  }
}
