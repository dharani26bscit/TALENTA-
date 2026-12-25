import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talenta/core/theme/app_theme.dart';
import 'package:talenta/screens/auth/auth_screen.dart';
import 'package:talenta/screens/auth/signup_screen.dart';
import 'package:talenta/screens/chat/chat_screen.dart';
import 'package:talenta/screens/dashboard/dashboard_screen.dart';
import 'package:talenta/screens/events/event_detail_screen.dart';
import 'package:talenta/screens/events/events_screen.dart';
import 'package:talenta/screens/explore/talent_profile_screen.dart';
import 'package:talenta/screens/main_shell.dart';
import 'package:talenta/screens/notifications/notifications_screen.dart';
import 'package:talenta/screens/profile/saved_skills_screen.dart';
import 'package:talenta/screens/showcase/showcase_detail_screen.dart';
import 'package:talenta/state/talenta_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpAtPhoneSize(
    WidgetTester tester,
    Widget screen, {
    bool dark = false,
  }) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = TalentaController();
    await controller.initialize();
    controller.loginWithDemoAccount();

    await tester.pumpWidget(
      TalentaScope(
        controller: controller,
        child: MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          home: screen,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Auth Login screen has zero overflow at 360x740', (tester) async {
    await pumpAtPhoneSize(tester, const AuthScreen());
  });

  testWidgets('Auth Sign Up screen has zero overflow at 360x740', (
    tester,
  ) async {
    await pumpAtPhoneSize(tester, const SignupScreen());
  });

  testWidgets('MainShell all 5 tabs have zero overflow at 360x740', (
    tester,
  ) async {
    await pumpAtPhoneSize(tester, const MainShell());
    for (final tab in ['Explore', 'Create', 'Requests', 'Profile', 'Home']) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
    }
  });

  testWidgets('Skill Details screen has zero overflow at 360x740', (
    tester,
  ) async {
    await pumpAtPhoneSize(tester, const ShowcaseDetailScreen(postId: 'p1'));
  });

  testWidgets('Talent Profile screen has zero overflow at 360x740', (
    tester,
  ) async {
    await pumpAtPhoneSize(tester, const TalentProfileScreen(studentId: 's1'));
  });

  testWidgets('Events & Event Detail have zero overflow at 360x740', (
    tester,
  ) async {
    await pumpAtPhoneSize(tester, const EventsScreen(showBackButton: true));
    await pumpAtPhoneSize(tester, const EventDetailScreen(eventId: 'e1'));
  });

  testWidgets('Chat screen has zero overflow at 360x740', (tester) async {
    await pumpAtPhoneSize(
      tester,
      const ChatScreen(peerId: 's3', topic: 'ESP32 Bluetooth Telemetry'),
    );
  });

  testWidgets('Saved Skills screen has zero overflow at 360x740', (
    tester,
  ) async {
    await pumpAtPhoneSize(tester, const SavedSkillsScreen());
  });

  testWidgets('Notifications screen has zero overflow at 360x740', (
    tester,
  ) async {
    await pumpAtPhoneSize(tester, const NotificationsScreen());
  });

  testWidgets('Dashboard screen has zero overflow at 360x740 (dark)', (
    tester,
  ) async {
    await pumpAtPhoneSize(tester, const DashboardScreen(), dark: true);
  });
}
