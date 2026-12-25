import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talenta/app.dart';
import 'package:talenta/screens/auth/auth_screen.dart';
import 'package:talenta/screens/auth/login_screen.dart';
import 'package:talenta/screens/auth/signup_screen.dart';
import 'package:talenta/screens/events/events_screen.dart';
import 'package:talenta/screens/profile/profile_screen.dart';
import 'package:talenta/state/talenta_controller.dart';
import 'package:talenta/widgets/event_card.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<TalentaController> pumpTalenta(
    WidgetTester tester, {
    bool signedIn = true,
  }) async {
    final controller = TalentaController();
    await controller.initialize();
    if (signedIn) {
      controller.loginWithDemoAccount();
    }
    await tester.pumpWidget(TalentaApp(controller: controller));
    await tester.pumpAndSettle();
    return controller;
  }

  testWidgets('shows login screen, toggles password visibility, and logs in', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester, signedIn: false);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);

    final passwordEditable = find.descendant(
      of: find.widgetWithText(TextFormField, 'Password'),
      matching: find.byType(EditableText),
    );
    expect(tester.widget<EditableText>(passwordEditable).obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(tester.widget<EditableText>(passwordEditable).obscureText, isFalse);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();
    expect(tester.widget<EditableText>(passwordEditable).obscureText, isTrue);

    final authScroll = find.descendant(
      of: find.byType(AuthScreen),
      matching: find.byType(Scrollable),
    ).first;
    final fillButton = find.text('Fill');
    await tester.scrollUntilVisible(fillButton, 150, scrollable: authScroll);
    await tester.pumpAndSettle();
    await tester.tap(fillButton);
    await tester.pumpAndSettle();

    final loginButton = find.descendant(
      of: find.byType(LoginScreen),
      matching: find.text('Login'),
    ).last;
    await tester.scrollUntilVisible(
      loginButton,
      -150,
      scrollable: authScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(controller.isAuthenticated, isTrue);
    expect(find.text('Spotlight'), findsOneWidget);
  });

  testWidgets('switches to Sign Up, creates account, and navigates home', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester, signedIn: false);

    await tester.tap(find.text('Sign Up').first);
    await tester.pumpAndSettle();
    expect(find.byType(SignupScreen), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);

    final authScroll = find.descendant(
      of: find.byType(SignupScreen),
      matching: find.byType(Scrollable),
    ).first;

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Ananya Rao',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'ananya@campus.edu',
    );
    final passwordField = find.widgetWithText(TextFormField, 'Password');
    await tester.scrollUntilVisible(passwordField, 150, scrollable: authScroll);
    await tester.enterText(passwordField, 'Talenta#99');

    final confirmField = find.widgetWithText(TextFormField, 'Confirm Password');
    await tester.scrollUntilVisible(confirmField, 150, scrollable: authScroll);
    await tester.enterText(confirmField, 'Talenta#99');

    final signUpButton = find.descendant(
      of: find.byType(SignupScreen),
      matching: find.text('Sign Up'),
    ).last;
    await tester.scrollUntilVisible(signUpButton, 180, scrollable: authScroll);
    await tester.pumpAndSettle();
    await tester.tap(signUpButton);
    await tester.pumpAndSettle();

    expect(controller.isAuthenticated, isTrue);
    expect(controller.currentUser.name, 'Ananya Rao');
    expect(find.text('Spotlight'), findsOneWidget);
  });

  testWidgets('renders showcase feed and navigates across all 4 tabs', (
    WidgetTester tester,
  ) async {
    await pumpTalenta(tester);

    expect(find.text('Talenta'), findsOneWidget);
    expect(find.text('Post Talent'), findsOneWidget);
    expect(find.text('Spotlight'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Explore'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Explore Talents'), findsOneWidget);
    expect(find.text('Aarav Menon'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Events'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Campus Events'), findsOneWidget);
    expect(find.text('Talenta Buildathon 2027'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('My Portfolio'), findsOneWidget);
    expect(find.text('Dharani K'), findsOneWidget);
  });

  testWidgets('creates a new showcase post from the Post Talent flow', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);

    await tester.tap(find.text('Post Talent'));
    await tester.pumpAndSettle();

    expect(find.text('Publish Showcase'), findsOneWidget);

    final titleField = find.widgetWithText(TextFormField, 'Title');
    await tester.ensureVisible(titleField);
    await tester.enterText(titleField, 'Campus Audio Atlas');

    final descriptionField = find.widgetWithText(TextFormField, 'Description');
    await tester.scrollUntilVisible(
      descriptionField,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      descriptionField,
      'A curated sound map capturing ambient melodies across the college.',
    );

    final tagsField = find.widgetWithText(
      TextFormField,
      'Tags (comma-separated)',
    );
    await tester.scrollUntilVisible(
      tagsField,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(tagsField, 'Audio, Flutter');

    final publishButton = find.text('Publish to Talenta');
    await tester.scrollUntilVisible(
      publishButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(publishButton);
    await tester.pumpAndSettle();

    expect(
      controller.allPosts.any((p) => p.title == 'Campus Audio Atlas'),
      isTrue,
    );
    final createdTitle = find.text('Campus Audio Atlas');
    await tester.scrollUntilVisible(
      createdTitle,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(createdTitle, findsWidgets);
  });

  testWidgets('registers for an event, toggles dark theme, and signs out', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Events'),
      ),
    );
    await tester.pumpAndSettle();

    expect(controller.isEventRegistered('e2'), isFalse);
    final eventsView = find.descendant(
      of: find.byType(EventsScreen),
      matching: find.byType(Scrollable),
    );
    final e2Card = find.widgetWithText(
      EventCard,
      'Twilight Acoustic Unplugged',
    );
    await tester.scrollUntilVisible(
      e2Card,
      200,
      scrollable: eventsView,
    );
    await tester.drag(eventsView, const Offset(0, -140));
    await tester.pumpAndSettle();
    final registerButton = find.descendant(
      of: e2Card,
      matching: find.text('Register'),
    );
    await tester.tap(registerButton);
    await tester.pumpAndSettle();
    expect(controller.isEventRegistered('e2'), isTrue);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    final profileView = find.descendant(
      of: find.byType(ProfileScreen),
      matching: find.byType(Scrollable),
    );
    final darkOption = find.text('Dark');
    await tester.scrollUntilVisible(
      darkOption,
      180,
      scrollable: profileView,
    );
    await tester.pumpAndSettle();
    await tester.tap(darkOption);
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);

    final signOutIcon = find.byTooltip('Sign out');
    await tester.scrollUntilVisible(
      signOutIcon,
      -200,
      scrollable: profileView,
    );
    await tester.pumpAndSettle();
    await tester.tap(signOutIcon);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(controller.isAuthenticated, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
