import 'package:material_ui/material_ui.dart';

import 'login_screen.dart';
import 'signup_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _showSignUp = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: _showSignUp
          ? SignupScreen(
              key: const ValueKey('signup_view'),
              onSwitchToLogin: () => setState(() => _showSignUp = false),
            )
          : LoginScreen(
              key: const ValueKey('login_view'),
              onSwitchToSignUp: () => setState(() => _showSignUp = true),
            ),
    );
  }
}
