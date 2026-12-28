import 'package:flutter/material.dart';

/// The deep teal gradient used behind the splash, the intro and the sign-in page.
const kDeepGradient = LinearGradient(
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
  colors: [Color(0xFF1A7F77), Color(0xFF115E59), Color(0xFF033C37)],
  stops: [0, 0.45, 1],
);

/// Shown for a moment while the app starts.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: kDeepGradient),
        child: Center(child: LogoBadge(size: 104)),
      ),
    );
  }
}

/// The Mawidi logo on a white rounded square.
class LogoBadge extends StatelessWidget {
  const LogoBadge({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      child: Image.asset('assets/logo.png', fit: BoxFit.contain),
    );
  }
}
