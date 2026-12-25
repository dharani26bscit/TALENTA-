import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';

class MonogramAvatar extends StatelessWidget {
  const MonogramAvatar({
    super.key,
    required this.initials,
    required this.accentIndex,
    this.radius = 22,
    this.showBorder = false,
  });

  final String initials;
  final int accentIndex;
  final double radius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.gradientAt(accentIndex);

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        border: showBorder
            ? Border.all(
                color: Theme.of(context).colorScheme.surface,
                width: 3,
              )
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.68,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
