import 'package:flutter_test/flutter_test.dart';
import 'package:mawidi/shared/arabic_text.dart';

void main() {
  test('Arabic digits become Latin digits', () {
    expect(latinDigits('٠٥٩٩١٢٣٤٥٦'), '0599123456');
  });

  test('search ignores common spelling differences', () {
    expect(searchable('أحمد'), searchable('احمد'));
    expect(searchable('عيادة'), searchable('عياده'));
  });
}
