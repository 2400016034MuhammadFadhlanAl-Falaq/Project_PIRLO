import 'package:flutter_test/flutter_test.dart';
import 'package:pirlo_app/theme/app_theme.dart';

void main() {
  test('AppColors provides expected primary color', () {
    expect(AppColors.primary.toARGB32(), 0xFF6B2147);
  });
}
