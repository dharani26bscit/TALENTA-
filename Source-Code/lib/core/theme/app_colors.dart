import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Core Blue & Purple brand palette
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color primaryLight = Color(0xFF4F46E5); // Indigo-Blue
  static const Color primaryDark = Color(0xFF818CF8); // Soft Indigo

  static const Color secondaryLight = Color(0xFF7C3AED); // Electric Purple
  static const Color secondaryDark = Color(0xFFC084FC); // Soft Violet

  static const Color tertiaryLight = Color(0xFF3B82F6); // Bright Blue
  static const Color tertiaryDark = Color(0xFF60A5FA); // Sky Blue

  // Light surfaces with subtle blue-lavender tint so white cards pop
  static const Color surfaceLight = Color(0xFFF4F6FF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color inputFillLight = Color(0xFFEEF2FF);
  static const Color borderLight = Color(0xFFDFE5F8);

  // Dark surfaces with deep midnight-indigo depth
  static const Color surfaceDark = Color(0xFF0B1026);
  static const Color cardDark = Color(0xFF151C3A);
  static const Color inputFillDark = Color(0xFF0F1630);
  static const Color borderDark = Color(0xFF2A3466);

  // Brand gradients
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [royalBlue, primaryLight, secondaryLight],
  );

  /// Curated blue, indigo, and purple gradient palettes for showcase banners,
  /// avatars, and event headers.
  static const List<List<Color>> gradients = [
    [Color(0xFF2563EB), Color(0xFF7C3AED)], // Royal Blue -> Purple
    [Color(0xFF4F46E5), Color(0xFF9333EA)], // Indigo -> Violet
    [Color(0xFF1D4ED8), Color(0xFF6366F1)], // Deep Blue -> Soft Indigo
    [Color(0xFF6D28D9), Color(0xFFA855F7)], // Deep Purple -> Orchid
    [Color(0xFF0284C7), Color(0xFF4F46E5)], // Azure -> Indigo
    [Color(0xFF4338CA), Color(0xFF7E22CE)], // Cobalt -> Rich Purple
    [Color(0xFF3B82F6), Color(0xFF8B5CF6)], // Bright Blue -> Lavender Purple
    [Color(0xFF3730A3), Color(0xFF2563EB)], // Midnight Indigo -> Royal Blue
  ];

  static List<Color> gradientAt(int index) {
    final safeIndex = index.abs() % gradients.length;
    return gradients[safeIndex];
  }
}
