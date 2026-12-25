import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talenta/app.dart';
import 'package:talenta/screens/auth/auth_screen.dart';
import 'package:talenta/screens/chat/chat_screen.dart';
import 'package:talenta/screens/dashboard/dashboard_screen.dart';
import 'package:talenta/screens/auth/login_screen.dart';
import 'package:talenta/screens/auth/signup_screen.dart';
import 'package:talenta/screens/events/events_screen.dart';
import 'package:talenta/screens/explore/explore_screen.dart';
import 'package:talenta/screens/notifications/notifications_screen.dart';
import 'package:talenta/screens/profile/edit_profile_sheet.dart';
import 'package:talenta/screens/profile/profile_screen.dart';
import 'package:talenta/screens/profile/saved_skills_screen.dart';
import 'package:talenta/screens/requests/requests_screen.dart';
import 'package:talenta/screens/showcase/create_showcase_screen.dart';
import 'package:talenta/screens/showcase/showcase_detail_screen.dart';
import 'package:talenta/state/talenta_controller.dart';
import 'package:talenta/widgets/event_card.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Finder navTab(String label) => find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  );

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

    final authScroll = find
        .descendant(
          of: find.byType(AuthScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final fillButton = find.text('Fill');
    await tester.scrollUntilVisible(fillButton, 150, scrollable: authScroll);
    await tester.pumpAndSettle();
    await tester.tap(fillButton);
    await tester.pumpAndSettle();

    final loginButton = find
        .descendant(
          of: find.byType(LoginScreen),
          matching: find.text('Login'),
        )
        .last;
    await tester.scrollUntilVisible(loginButton, -150, scrollable: authScroll);
    await tester.pumpAndSettle();
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(controller.isAuthenticated, isTrue);
    expect(find.text('Featured Skills'), findsOneWidget);
  });

  testWidgets('switches to Sign Up, creates account, and navigates home', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester, signedIn: false);

    await tester.tap(find.text('Sign Up').first);
    await tester.pumpAndSettle();
    expect(find.byType(SignupScreen), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);

    final authScroll = find
        .descendant(
          of: find.byType(SignupScreen),
          matching: find.byType(Scrollable),
        )
        .first;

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

    final signUpButton = find
        .descendant(
          of: find.byType(SignupScreen),
          matching: find.text('Sign Up'),
        )
        .last;
    await tester.scrollUntilVisible(signUpButton, 180, scrollable: authScroll);
    await tester.pumpAndSettle();
    await tester.tap(signUpButton);
    await tester.pumpAndSettle();

    expect(controller.isAuthenticated, isTrue);
    expect(controller.currentUser.name, 'Ananya Rao');
    expect(find.text('Featured Skills'), findsOneWidget);
  });

  testWidgets('navigates across Home, Explore, Create, Requests, and Profile', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);

    expect(navTab('Home'), findsOneWidget);
    expect(navTab('Explore'), findsOneWidget);
    expect(navTab('Create'), findsOneWidget);
    expect(navTab('Requests'), findsOneWidget);
    expect(navTab('Profile'), findsOneWidget);
    expect(find.text('Featured Skills'), findsOneWidget);

    await tester.tap(navTab('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Skills'), findsOneWidget);
    expect(find.text('Filter by Category'), findsOneWidget);
    expect(find.text('Sort By'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilterChip, 'A–Z'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('List view'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Mentors ('));
    await tester.pumpAndSettle();
    expect(find.text('Sort Mentors'), findsOneWidget);
    final exploreScroll = find
        .descendant(
          of: find.byType(ExploreScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Aarav Menon'),
      200,
      scrollable: exploreScroll,
    );
    expect(find.text('Aarav Menon'), findsOneWidget);

    await tester.tap(navTab('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Offer a Skill'), findsWidgets);
    expect(find.text('Request a Skill'), findsOneWidget);

    await tester.tap(navTab('Requests'));
    await tester.pumpAndSettle();
    expect(find.byType(RequestsScreen), findsOneWidget);
    expect(find.textContaining('Received ('), findsOneWidget);
    expect(find.textContaining('Sent ('), findsOneWidget);
    expect(find.textContaining('Pending ('), findsOneWidget);
    expect(find.textContaining('Accepted ('), findsOneWidget);
    expect(find.textContaining('Rejected ('), findsOneWidget);
    final statusScroll = find
        .descendant(
          of: find.byType(RequestsScreen),
          matching: find.byType(Scrollable),
        )
        .last;
    await tester.scrollUntilVisible(
      find.textContaining('Completed ('),
      150,
      scrollable: statusScroll,
    );
    expect(find.textContaining('Completed ('), findsOneWidget);
    expect(find.text('Flutter UI Animations'), findsOneWidget);

    final pendingBefore = controller.pendingIncomingRequestsCount;
    final acceptButton = find
        .descendant(
          of: find.byType(RequestsScreen),
          matching: find.widgetWithText(FilledButton, 'Accept'),
        )
        .first;
    await tester.scrollUntilVisible(
      acceptButton,
      150,
      scrollable: find
          .descendant(
            of: find.byType(RequestsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(acceptButton);
    await tester.pumpAndSettle();
    expect(controller.pendingIncomingRequestsCount, pendingBefore - 1);

    await tester.tap(navTab('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('My Portfolio'), findsOneWidget);
    expect(find.text('Dharani K'), findsOneWidget);
    expect(find.text('Skills Offered'), findsOneWidget);
    expect(find.text('Skills Learning'), findsOneWidget);
  });

  testWidgets('publishes a showcase from the Create tab and returns Home', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);

    await tester.tap(navTab('Create'));
    await tester.pumpAndSettle();

    final createScroll = find
        .descendant(
          of: find.byType(CreateShowcaseScreen),
          matching: find.byType(Scrollable),
        )
        .first;

    final titleField = find.widgetWithText(TextFormField, 'Title');
    await tester.scrollUntilVisible(
      titleField,
      150,
      scrollable: createScroll,
    );
    await tester.enterText(titleField, 'Campus Audio Atlas');

    final descriptionField = find.widgetWithText(TextFormField, 'Description');
    await tester.scrollUntilVisible(
      descriptionField,
      200,
      scrollable: createScroll,
    );
    await tester.enterText(
      descriptionField,
      'A curated sound map capturing ambient melodies across the college.',
    );

    final tagsField = find.widgetWithText(
      TextFormField,
      'Tags (comma-separated, optional)',
    );
    await tester.scrollUntilVisible(
      tagsField,
      200,
      scrollable: createScroll,
    );
    await tester.enterText(tagsField, 'Audio, Flutter');

    final publishButton = find.text('Publish Skill');
    await tester.scrollUntilVisible(
      publishButton,
      200,
      scrollable: createScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(publishButton);
    await tester.pumpAndSettle();

    expect(
      controller.allPosts.any((p) => p.title == 'Campus Audio Atlas'),
      isTrue,
    );
    expect(find.text('Featured Skills'), findsOneWidget);
  });

  testWidgets('opens Events from Home, registers, toggles dark, signs out', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.byType(EventsScreen), findsOneWidget);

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

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(navTab('Profile'));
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

  testWidgets('opens Skill Details and sends a learning option request', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);
    final initialSent = controller.skillRequests.length;

    await tester.tap(navTab('Explore'));
    await tester.pumpAndSettle();

    final skillCard = find.text('CampusPulse Design System 2.0').first;
    await tester.scrollUntilVisible(
      skillCard,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ExploreScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(skillCard);
    await tester.pumpAndSettle();

    final detailScroll = find
        .descendant(
          of: find.byType(ShowcaseDetailScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    expect(find.text('Skill Details'), findsOneWidget);
    expect(find.text('About this Skill'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Mentor Profile'),
      250,
      scrollable: detailScroll,
    );
    expect(find.text('Mentor Profile'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Learning Options'),
      250,
      scrollable: detailScroll,
    );
    expect(find.text('Learning Options'), findsOneWidget);

    final requestBtn = find.widgetWithText(FilledButton, 'Request');
    await tester.scrollUntilVisible(
      requestBtn,
      200,
      scrollable: detailScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(requestBtn);
    await tester.pumpAndSettle();

    expect(controller.skillRequests.length, initialSent + 1);

    final requestToLearnBtn = find.text('Request to Learn');
    await tester.scrollUntilVisible(
      requestToLearnBtn,
      200,
      scrollable: detailScroll,
    );
    await tester.pumpAndSettle();
    await tester.tap(requestToLearnBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Online Video Call'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Message'),
      'Excited to learn design systems together!',
    );
    await tester.tap(find.text('Send Learning Request'));
    await tester.pumpAndSettle();

    expect(controller.skillRequests.length, initialSent + 2);
    expect(
      controller.skillRequests.any(
        (r) =>
            r.skillTopic.contains('Online Video Call') &&
            r.message == 'Excited to learn design systems together!',
      ),
      isTrue,
    );
  });

  testWidgets('edits profile name, bio, and skills live', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);

    await tester.tap(navTab('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();

    final sheetScroll = find
        .descendant(
          of: find.byType(EditProfileSheet),
          matching: find.byType(Scrollable),
        )
        .first;

    final nameField = find.widgetWithText(TextFormField, 'Full Name');
    await tester.enterText(nameField, 'Dharani Dev');

    final bioField = find.widgetWithText(TextFormField, 'Bio');
    await tester.scrollUntilVisible(bioField, 180, scrollable: sheetScroll);
    await tester.enterText(bioField, 'Building modern Flutter skill apps.');

    final offeredField = find.widgetWithText(
      TextFormField,
      'Skills Offered (comma-separated)',
    );
    await tester.scrollUntilVisible(offeredField, 180, scrollable: sheetScroll);
    await tester.enterText(offeredField, 'Flutter, Design Systems');

    final learningField = find.widgetWithText(
      TextFormField,
      'Skills Learning (comma-separated)',
    );
    await tester.scrollUntilVisible(
      learningField,
      180,
      scrollable: sheetScroll,
    );
    await tester.enterText(learningField, 'Korean, Piano');

    final saveBtn = find.text('Save Changes');
    await tester.scrollUntilVisible(saveBtn, 180, scrollable: sheetScroll);
    await tester.pumpAndSettle();
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(controller.currentUser.name, 'Dharani Dev');
    expect(controller.currentUser.bio, 'Building modern Flutter skill apps.');
    expect(controller.currentUser.skills, ['Flutter', 'Design Systems']);
    expect(controller.currentUser.learningSkills, ['Korean', 'Piano']);
    expect(find.text('Dharani Dev'), findsOneWidget);
    expect(find.text('Building modern Flutter skill apps.'), findsOneWidget);
    expect(find.text('Design Systems'), findsOneWidget);
    expect(find.text('Korean'), findsOneWidget);
  });

  testWidgets('opens local demo chat from an accepted request and sends reply', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);

    await tester.tap(navTab('Requests'));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Accepted ('));
    await tester.pumpAndSettle();

    final chatBtn = find.descendant(
      of: find.byType(RequestsScreen),
      matching: find.text('Chat'),
    );
    await tester.tap(chatBtn);
    await tester.pumpAndSettle();

    expect(find.byType(ChatScreen), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Write a message...'),
      'Sounds awesome, see you soon!',
    );
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();

    expect(find.text('Sounds awesome, see you soon!'), findsOneWidget);
    expect(
      controller.messagesWith('s3').any(
        (m) => m.text == 'Sounds awesome, see you soon!',
      ),
      isTrue,
    );
  });

  testWidgets('opens Saved Skills page from Home and removes a saved skill', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);
    expect(controller.bookmarkedPosts, isNotEmpty);
    final savedTitle = controller.bookmarkedPosts.first.title;

    await tester.tap(find.byTooltip('Saved skills'));
    await tester.pumpAndSettle();

    expect(find.byType(SavedSkillsScreen), findsOneWidget);
    expect(find.text(savedTitle), findsOneWidget);

    await tester.tap(find.byTooltip('Remove from favorites'));
    await tester.pumpAndSettle();

    expect(find.text('No saved skills yet'), findsOneWidget);
    expect(controller.bookmarkedPosts, isEmpty);
  });

  testWidgets('opens Notifications screen and marks all read', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);
    expect(controller.unreadNotificationsCount, greaterThan(0));

    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('New skill swap request'), findsOneWidget);
    expect(find.text('Request accepted!'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(controller.unreadNotificationsCount, 0);
  });

  testWidgets('opens Dashboard showing all 4 live KPI metrics', (
    WidgetTester tester,
  ) async {
    await pumpTalenta(tester);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Skills Offered'), findsOneWidget);
    expect(find.text('Skills Learning'), findsOneWidget);
    expect(find.text('Active Requests'), findsWidgets);
    expect(find.text('Completed Exchanges'), findsWidgets);
    expect(find.text('Exchange Progress'), findsOneWidget);
  });
}
