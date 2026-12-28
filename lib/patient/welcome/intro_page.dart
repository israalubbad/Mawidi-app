import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';
import '../widgets/soft_ui.dart';
import 'intro_art.dart';
import 'splash_view.dart';

/// Three short screens that explain the app on the first launch.
class IntroPage extends StatefulWidget {
  const IntroPage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  static const _slides = [
    (SearchArt(), 'طبيبك أقرب إليك', 'ابحث عن العيادات والأطباء بالاسم أو حسب التخصص.'),
    (TimeArt(), 'اختر الوقت المناسب', 'شاهد الأوقات المتاحة واحجز بدون اتصال أو مشوار للعيادة.'),
    (TicketArt(), 'موعدك مؤكد فورًا', 'يظهر رقم حجزك مباشرة، ويمكنك إلغاء الموعد من جوالك.'),
  ];

  final _pages = PageController();
  int _index = 0;

  bool get _last => _index == _slides.length - 1;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_last) return widget.onDone();
    _pages.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: kDeepGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              SizedBox(
                height: 52,
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: _last
                      ? null
                      : TextButton(
                          onPressed: widget.onDone,
                          style: TextButton.styleFrom(foregroundColor: Colors.white),
                          child: const Text('تخطي'),
                        ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (i) => setState(() => _index = i),
                  children: [
                    for (final (art, _, _) in _slides)
                      // Scales down on short screens instead of overflowing.
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(width: 320, height: 320, child: art),
                        ),
                      ),
                  ],
                ),
              ),
              _panel(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _panel() {
    final (_, title, text) = _slides[_index];
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(28, 28, 28, 24 + MediaQuery.paddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Column(
              key: ValueKey(_index),
              children: [
                Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ConstrainedBox(
                  // Room for two lines, so the panel keeps its height.
                  constraints: const BoxConstraints(minHeight: 54),
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kMuted, fontSize: 15, height: 1.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [for (var i = 0; i < _slides.length; i++) _dot(i == _index)],
          ),
          const SizedBox(height: 24),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            onPressed: _next,
            child: Text(_last ? 'ابدأ الآن' : 'التالي', style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Widget _dot(bool active) => AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        width: active ? 28 : 8,
        height: 8,
        decoration: BoxDecoration(
          color: active ? kTeal : kLine,
          borderRadius: BorderRadius.circular(99),
        ),
      );
}
