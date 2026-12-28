import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/soft_ui.dart';

/// Pictures for the intro, drawn with the app's own cards and icons.
/// Each one is laid out on a 320 x 320 canvas over a soft glow.
class _Canvas extends StatelessWidget {
  const _Canvas({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    Widget ring(double size, double alpha) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: alpha),
          ),
        );
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: child),
      ),
      // The art is a picture, so the phone's font size must not stretch it.
      child: MediaQuery.withNoTextScaling(
        child: Stack(
          alignment: Alignment.center,
          children: [ring(320, 0.06), ring(230, 0.08), ...children],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, {this.size = 56});

  final AppIcons icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: kMint, borderRadius: BorderRadius.circular(size * 0.34)),
        child: AppIcon(icon, size: size * 0.5),
      );
}

const _bold = TextStyle(fontWeight: FontWeight.w800, fontSize: 15);

/// Finding a clinic: a search box above department cards.
class SearchArt extends StatelessWidget {
  const SearchArt({super.key});

  @override
  Widget build(BuildContext context) {
    Widget card(AppIcons icon, String text) => SizedBox(
          width: 124,
          child: SoftCard(
            child: Column(
              children: [_Badge(icon), const SizedBox(height: 10), Text(text, style: _bold)],
            ),
          ),
        );
    return _Canvas(
      children: [
        const Positioned(
          top: 34,
          left: 16,
          right: 16,
          child: SoftCard(
            child: Row(
              children: [
                AppIcon(AppIcons.search),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ابحث عن عيادة أو طبيب',
                    maxLines: 1,
                    style: TextStyle(color: kMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(top: 122, right: 26, child: card(AppIcons.doctor, 'طبيب')),
        Positioned(top: 148, left: 26, child: card(AppIcons.clinic, 'عيادة')),
      ],
    );
  }
}

/// Choosing a time: a calendar title and a grid of slots, one selected.
class TimeArt extends StatelessWidget {
  const TimeArt({super.key});

  @override
  Widget build(BuildContext context) {
    Widget slot(String text, {bool on = false}) => Container(
          width: 74,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? kTeal : kMint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Text(
            text,
            style: TextStyle(color: on ? Colors.white : kTeal, fontWeight: FontWeight.w700),
          ),
        );
    return _Canvas(
      children: [
        SizedBox(
          width: 280,
          child: SoftCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    _Badge(AppIcons.calendar, size: 46),
                    SizedBox(width: 12),
                    Expanded(child: Text('اختر الوقت', style: _bold)),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 9,
                  runSpacing: 10,
                  children: [
                    slot('9:00 ص'),
                    slot('9:30 ص'),
                    slot('10:00 ص', on: true),
                    slot('10:30 ص'),
                    slot('11:00 ص'),
                    slot('11:30 ص'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The result: a confirmed booking ticket.
class TicketArt extends StatelessWidget {
  const TicketArt({super.key});

  @override
  Widget build(BuildContext context) {
    return const _Canvas(
      children: [
        SizedBox(
          width: 264,
          child: SoftCard(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: kTeal,
                  child: AppIcon(AppIcons.check, size: 36, color: Colors.white, stroke: 2.4),
                ),
                SizedBox(height: 14),
                Text('تم تأكيد موعدك', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                SizedBox(height: 12),
                Divider(color: kLine),
                SizedBox(height: 8),
                IconLine(AppIcons.calendar, 'اليوم والتاريخ'),
                SizedBox(height: 6),
                IconLine(AppIcons.clock, 'وقت الموعد'),
                SizedBox(height: 6),
                IconLine(AppIcons.pin, 'عنوان العيادة'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
