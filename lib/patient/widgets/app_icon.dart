import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../shared/app_theme.dart';

/// The patient app's icons, all drawn with the prototype's thin rounded line.
/// Arrows are named by meaning: in Arabic, "forward" points left.
enum AppIcons {
  home('M4 11l8-7 8 7v7.5a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2zM9.5 20.5v-5.5h5v5.5'),
  doctor('M6.5 3H5v5.5a4.5 4.5 0 0 0 9 0V3h-1.5M9.5 13v2.5a4.75 4.75 0 0 0 9.5 0V13M19 13a2 2 0 1 0 0-4 2 2 0 0 0 0 4z'),
  calendar('M7.5 5h9A3.5 3.5 0 0 1 20 8.5V17a3.5 3.5 0 0 1-3.5 3.5h-9A3.5 3.5 0 0 1 4 17V8.5A3.5 3.5 0 0 1 7.5 5zM4 10h16M8 3v4M16 3v4'),
  user('M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM5 20.5c0-3.6 3-6 7-6s7 2.4 7 6'),
  clinic('M5 20.5v-14a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2v14M3 20.5h18M12 7.5v5M9.5 10h5M10 20.5V17h4v3.5'),
  search('M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14zM16.2 16.2L21 21'),
  pin('M12 21.5s7.25-6.2 7.25-11.75a7.25 7.25 0 0 0-14.5 0C4.75 15.3 12 21.5 12 21.5zM12 12.25a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5z'),
  clock('M12 20.75a8.75 8.75 0 1 0 0-17.5 8.75 8.75 0 0 0 0 17.5zM12 7.25V12l3.25 2'),
  phone('M7 4h2.5L11 8 9 9.5a11 11 0 0 0 5.5 5.5L16 13l4 1.5V17a3 3 0 0 1-3 3C10.5 20 4 13.5 4 7a3 3 0 0 1 3-3z'),
  check('M5 12.5l4.5 4.5L19 7.5'),
  shield('M12 3l7 2.5V11c0 4.8-3 8.2-7 10-4-1.8-7-5.2-7-10V5.5zM9 11.8l2.2 2.2 4-4.2'),
  sun('M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M18.7 5.3l-1.4 1.4M6.7 17.3l-1.4 1.4'),
  moon('M20 14.5A8.5 8.5 0 0 1 9.5 4a8.5 8.5 0 1 0 10.5 10.5z'),
  mail('M5.5 5.5h13a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2h-13a2 2 0 0 1-2-2v-9a2 2 0 0 1 2-2zM4 7.5l8 6 8-6'),
  lock('M7 10.5h10a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-6a2 2 0 0 1 2-2zM8 10.5v-3a4 4 0 0 1 8 0v3'),
  logout('M14 4.5H7a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h7M10 12h10M17 9l3 3-3 3'),
  forward('M15 5l-7 7 7 7'),
  back('M9 5l7 7-7 7');

  const AppIcons(this.path);

  final String path;
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = 22, this.color = kTeal, this.stroke = 1.75});

  final AppIcons icon;
  final double size;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    final hex = (color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
      'stroke="#$hex" stroke-width="$stroke" stroke-linecap="round" stroke-linejoin="round">'
      '<path d="${icon.path}"/></svg>',
      width: size,
      height: size,
    );
  }
}
