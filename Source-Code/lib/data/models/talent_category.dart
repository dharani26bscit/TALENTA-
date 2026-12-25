import 'package:material_ui/material_ui.dart';

enum TalentCategory {
  all('All', Icons.auto_awesome_rounded, 0),
  technology('Technology', Icons.memory_rounded, 0),
  art('Art', Icons.brush_rounded, 3),
  music('Music', Icons.music_note_rounded, 1),
  languages('Languages', Icons.translate_rounded, 4),
  fitness('Fitness', Icons.fitness_center_rounded, 6),
  business('Business', Icons.business_center_rounded, 2),
  design('Design', Icons.palette_rounded, 3),
  development('Dev', Icons.code_rounded, 0),
  photography('Photo', Icons.camera_alt_rounded, 2),
  aiMl('AI / ML', Icons.psychology_rounded, 6),
  robotics('Robotics', Icons.precision_manufacturing_rounded, 4),
  performing('Stage', Icons.theater_comedy_rounded, 7);

  const TalentCategory(this.label, this.icon, this.defaultAccentIndex);

  final String label;
  final IconData icon;
  final int defaultAccentIndex;

  static List<TalentCategory> get selectable =>
      values.where((c) => c != TalentCategory.all).toList();

  static TalentCategory fromName(String? value) {
    return values.firstWhere(
      (c) => c.name == value,
      orElse: () => TalentCategory.technology,
    );
  }
}
