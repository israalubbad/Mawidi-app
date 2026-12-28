import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../shared/app_theme.dart';
import 'app_icon.dart';

/// Rounded-square photo, or a mint placeholder icon when there is no photo yet.
class PhotoAvatar extends StatelessWidget {
  const PhotoAvatar({
    super.key,
    this.photo = '',
    this.size = 52,
    this.icon = AppIcons.doctor,
  });

  final String photo;
  final double size;
  final AppIcons icon;

  @override
  Widget build(BuildContext context) {
    final placeholder = Center(child: AppIcon(icon, size: size * 0.46));
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: kMint,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: photo.isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: photo,
              fit: BoxFit.cover,
              placeholder: (_, _) => const SizedBox.shrink(),
              errorWidget: (_, _, _) => placeholder,
            ),
    );
  }
}
