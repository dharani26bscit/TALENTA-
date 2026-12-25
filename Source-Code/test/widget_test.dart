import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talenta/app.dart';
import 'package:talenta/screens/events/events_screen.dart';
import 'package:talenta/screens/profile/profile_screen.dart';
import 'package:talenta/state/talenta_controller.dart';
import 'package:talenta/widgets/event_card.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<TalentaController> pumpTalenta(WidgetTester tester) async {
    final controller = TalentaController();
    await controller.initialize();
    await tester.pumpWidget(TalentaApp(controller: controller));
    await tester.pumpAndSettle();
    return controller;
  }

  testWidgets('renders showcase feed and navigates across all 4 tabs', (
    WidgetTester tester,
  ) async {
    await pumpTalenta(tester);

    expect(find.text('Talenta'), findsOneWidget);
    expect(find.text('Post Talent'), findsOneWidget);
    expect(find.text('Latest Showcases'), findsOneWidget);

    await tester.tap(find.text('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Talents'), findsOneWidget);
    expect(find.text('Aarav Menon'), findsOneWidget);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();
    expect(find.text('Campus Events'), findsOneWidget);
    expect(find.text('Talenta Buildathon 2027'), findsOneWidget);

    await tester.tap(find.text('Profile'));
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
    expect(find.text('Campus Audio Atlas'), findsWidgets);
  });

  testWidgets('registers for an event and toggles dark theme', (
    WidgetTester tester,
  ) async {
    final controller = await pumpTalenta(tester);

    await tester.tap(find.text('Events'));
    await tester.pumpAndSettle();

    expect(controller.isEventRegistered('e2'), isFalse);
    final eventsView = find.descendant(
      of: find.byType(EventsScreen),
      matching: find.byType(Scrollable),
    );
    final e2Card = find.widgetWithText(EventCard, 'Twilight Acoustic Unplugged');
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
  });
}
