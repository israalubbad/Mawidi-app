import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../../shared/cloudinary.dart';

/// Shows the doctor's photo and lets the clinic pick a new one.
/// The picked image is uploaded to Cloudinary, and its URL goes to [onChanged].
class DoctorPhotoPicker extends StatefulWidget {
  const DoctorPhotoPicker({
    super.key,
    required this.photo,
    required this.onChanged,
  });

  final String photo;
  final ValueChanged<String> onChanged;

  @override
  State<DoctorPhotoPicker> createState() => _DoctorPhotoPickerState();
}

class _DoctorPhotoPickerState extends State<DoctorPhotoPicker> {
  bool _busy = false;
  String? _error;

  Future<void> _pick() async {
    setState(() => _error = null);
    try {
      // Opening the picker can fail too (for example, the browser blocks it).
      const images = XTypeGroup(
        label: 'images',
        extensions: ['jpg', 'jpeg', 'png', 'webp'],
        mimeTypes: ['image/jpeg', 'image/png', 'image/webp'],
      );
      final file = await openFile(acceptedTypeGroups: [images]);
      if (file == null) return;
      setState(() => _busy = true);
      final bytes = await file.readAsBytes();
      // A stuck upload must not leave the button disabled forever.
      final url = await Cloudinary.upload(bytes, file.name)
          .timeout(const Duration(seconds: 30));
      widget.onChanged(url);
    } catch (e) {
      debugPrint('Photo pick/upload failed: $e');
      if (mounted) {
        final reason = '$e';
        setState(() => _error =
            'ما قدرنا نرفع الصورة: ${reason.length > 160 ? reason.substring(0, 160) : reason}');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPhoto = widget.photo.isNotEmpty;
    return Row(
      children: [
        CircleAvatar(
          radius: 36,
          backgroundColor: const Color(0xFFD9F5F1),
          backgroundImage:
              hasPhoto ? CachedNetworkImageProvider(widget.photo) : null,
          child: hasPhoto
              ? null
              : Icon(Icons.person_outline, size: 36, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _pick,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(hasPhoto ? 'تغيير الصورة' : 'إضافة صورة'),
              ),
              if (_busy) ...[
                const SizedBox(height: 8),
                const LinearProgressIndicator(),
              ],
              if (_error != null) ...[
                const SizedBox(height: 6),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
