import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';
import '../welcome/splash_view.dart';
import '../widgets/account_form.dart';
import '../widgets/app_icon.dart';

/// Sign-in page, with a clear way to continue without an account.
/// It opens after the intro, and later from the account tab.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key, required this.onDone, this.canGoBack = false});

  /// Called after signing in, and also when the patient skips.
  final VoidCallback onDone;
  final bool canGoBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: kDeepGradient),
        child: SafeArea(
          bottom: false,
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: IntrinsicHeight(
                  child: Column(children: [_header(context), Expanded(child: _panel(context))]),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Stack(
      children: [
        const SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 32, 20, 28),
            child: Column(
              children: [
                LogoBadge(size: 76),
                SizedBox(height: 14),
                Text(
                  'أهلًا بك في موعدي',
                  style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800),
                ),
                Text(
                  'احجز موعدك بسهولة',
                  style: TextStyle(color: Color(0xFFCDEBE7), fontSize: 14, height: 1.8),
                ),
              ],
            ),
          ),
        ),
        if (canGoBack)
          PositionedDirectional(
            top: 8,
            start: 8,
            child: IconButton(
              tooltip: 'رجوع',
              onPressed: () => Navigator.pop(context),
              icon: const AppIcon(AppIcons.back, color: Colors.white, stroke: 2.2),
            ),
          ),
      ],
    );
  }

  Widget _panel(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24, 26, 24, 20 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: Column(
        children: [
          AccountForm(onDone: onDone),
          const SizedBox(height: 6),
          TextButton(
            onPressed: onDone,
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            child: const Text(
              'المتابعة بدون حساب',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}
