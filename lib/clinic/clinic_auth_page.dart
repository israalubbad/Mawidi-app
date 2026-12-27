import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Login and sign-up page for clinics, using email and password.
class ClinicAuthPage extends StatefulWidget {
  const ClinicAuthPage({super.key});

  @override
  State<ClinicAuthPage> createState() => _ClinicAuthPageState();
}

class _ClinicAuthPageState extends State<ClinicAuthPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      final email = _email.text.trim();
      final password = _password.text;
      if (_signUp) {
        final cred = await auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        // New clinics wait for admin approval before they can use the shell.
        await FirebaseFirestore.instance
            .collection('clinics')
            .doc(cred.user!.uid)
            .set({
              'email': email,
              'status': 'pending',
              'createdAt': FieldValue.serverTimestamp(),
            });
      } else {
        await auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
      // On success, the auth gate in clinic_app.dart shows the shell.
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = _messageFor(e.code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Turns a Firebase error code into a short Arabic message.
  String _messageFor(String code) => switch (code) {
    'invalid-email' => 'الإيميل غير صحيح',
    'email-already-in-use' => 'هذا الإيميل مسجل من قبل',
    'weak-password' => 'كلمة السر لازم تكون 6 أحرف أو أكثر',
    'invalid-credential' || 'wrong-password' || 'user-not-found' =>
      'الإيميل أو كلمة السر غلط',
    _ => 'صار خطأ، جربي مرة ثانية',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Image.asset('assets/logo.png', height: 96),
                const SizedBox(height: 12),
                Text(
                  _signUp ? 'إنشاء حساب عيادة' : 'تسجيل دخول العيادة',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'الإيميل'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'كلمة السر'),
                  onSubmitted: (_) => _busy ? null : _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: Text(_signUp ? 'إنشاء الحساب' : 'دخول'),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _signUp = !_signUp;
                          _error = null;
                        }),
                  child: Text(
                    _signUp
                        ? 'عندي حساب، سجّل دخول'
                        : 'ما عندي حساب، أنشئ حساب',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
