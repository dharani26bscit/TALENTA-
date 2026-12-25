import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color primaryLight = Color(0xFF4F46E5);
  static const Color primaryDark = Color(0xFF818CF8);
  static const Color secondaryLight = Color(0xFFF97316);
  static const Color secondaryDark = Color(0xFFFB923C);
  static const Color tertiaryLight = Color(0xFF0D9488);
  static const Color tertiaryDark = Color(0xFF2DD4BF);

  static const Color surfaceLight = Color(0xFFF8F9FC);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE5E7EB);

  static const Color surfaceDark = Color(0xFF0F172A);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color borderDark = Color(0xFF334155);

  /// Curated vibrant gradient palettes used for offline showcase banners,
  /// talent avatars, and event headers.
  static const List<List<Color>> gradients = [
    [Color(0xFF4F46E5), Color(0xFF7C3AED)], // Indigo -> Violet
    [Color(0xFFF97316), Color(0xFFEC4899)], // Coral -> Rose
    [Color(0xFF0D9488), Color(0xFF2563EB)], // Teal -> Blue
    [Color(0xFFDB2777), Color(0xFF9333EA)], // Pink -> Purple
    [Color(0xFF059669), Color(0xFF0891B2)], // Emerald -> Cyan
    [Color(0xFFD97706), Color(0xFFDC2626)], // Amber -> Crimson
    [Color(0xFF2563EB), Color(0xFF06B6D4)], // Royal Blue -> Sky
    [Color(0xFF4338CA), Color(0xFF0F766E)], // Deep Indigo -> Teal
  ];

  static List<Color> gradientAt(int index) {
    final safeIndex = index.abs() % gradients.length;
    return gradients[safeIndex];
  }
}
