import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:mawidi/shared/cloudinary.dart';

void main() {
  test('upload refuses to run when .env is missing', () async {
    // No .env is loaded in tests, so the settings are empty.
    await expectLater(
      Cloudinary.upload(Uint8List(0), 'photo.jpg'),
      throwsStateError,
    );
  });
}
