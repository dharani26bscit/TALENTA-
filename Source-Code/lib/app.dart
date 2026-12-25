import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/main_shell.dart';
import 'state/talenta_controller.dart';

class TalentaApp extends StatelessWidget {
  const TalentaApp({super.key, required this.controller});

  final TalentaController controller;

  @override
  Widget build(BuildContext context) {
    return TalentaScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'Talenta',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: controller.themeMode,
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: controller.isAuthenticated
                  ? const MainShell(key: ValueKey('talenta_home'))
                  : const AuthScreen(key: ValueKey('talenta_auth')),
            ),
          );
        },
      ),
    );
  }
}
