import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';
import '../auth/patient_auth.dart';
import 'app_icon.dart';
import 'google_button.dart';
import 'icon_input.dart';
import 'mode_switch.dart';
import 'soft_ui.dart';

/// Sign-in and sign-up on one form, by Google or by email.
class AccountForm extends StatefulWidget {
  const AccountForm({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<AccountForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _hidden = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Runs one request at a time. Returns true when it worked.
  Future<bool> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    var ok = false;
    try {
      await action();
      ok = true;
    } on FirebaseAuthException catch (e) {
      error = PatientAuth.message(e.code);
    } catch (_) {
      error = PatientAuth.message('');
    }
    if (!mounted) return false;
    setState(() {
      _busy = false;
      _error = error;
    });
    return ok;
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.length < 6) {
      setState(() => _error = 'اكتب البريد وكلمة مرور من 6 أحرف على الأقل');
      return;
    }
    final ok = await _run(
      () => _signUp ? PatientAuth.signUp(email, password) : PatientAuth.signIn(email, password),
    );
    if (ok) widget.onDone();
  }

  Future<void> _google() async {
    if (await _run(PatientAuth.google)) widget.onDone();
  }

  Future<void> _forgot() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'اكتب بريدك أولًا، ثم اضغط "نسيت كلمة المرور؟"');
      return;
    }
    if (await _run(() => PatientAuth.resetPassword(email)) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('إذا كان البريد مسجّلًا، سيصلك رابط لتغيير كلمة المرور')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ModeSwitch(
          labels: const ['تسجيل الدخول', 'حساب جديد'],
          index: _signUp ? 1 : 0,
          onChanged: (i) => setState(() {
            _signUp = i == 1;
            _error = null;
          }),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          decoration: iconInput('البريد الإلكتروني', AppIcons.mail),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _password,
          obscureText: _hidden,
          onSubmitted: (_) => _busy ? null : _submit(),
          decoration: iconInput('كلمة المرور', AppIcons.lock).copyWith(
            suffixIcon: TextButton(
              onPressed: () => setState(() => _hidden = !_hidden),
              child: Text(_hidden ? 'إظهار' : 'إخفاء'),
            ),
          ),
        ),
        if (_signUp)
          const SizedBox(height: 14)
        else
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: _busy ? null : _forgot,
              child: const Text('نسيت كلمة المرور؟'),
            ),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(_error!, style: const TextStyle(color: Color(0xFFB42318))),
          ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
          onPressed: _busy ? null : _submit,
          child: Text(
            _busy ? 'لحظة...' : (_signUp ? 'إنشاء الحساب' : 'دخول'),
            style: const TextStyle(fontSize: 16),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Expanded(child: Divider(color: kLine)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('أو', style: TextStyle(color: kMuted)),
              ),
              Expanded(child: Divider(color: kLine)),
            ],
          ),
        ),
        GoogleButton(onPressed: _busy ? null : _google),
      ],
    );
  }
}
