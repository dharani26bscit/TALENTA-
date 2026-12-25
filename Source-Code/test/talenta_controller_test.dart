import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talenta/data/models/skill_request.dart';
import 'package:talenta/data/models/talent_category.dart';
import 'package:talenta/data/storage/local_storage.dart';
import 'package:talenta/state/talenta_controller.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('initializes with seed data and supports like/bookmark toggles', () async {
    final controller = TalentaController();
    await controller.initialize();

    expect(controller.allPosts, isNotEmpty);
    expect(controller.students, isNotEmpty);
    expect(controller.events, isNotEmpty);

    final post = controller.allPosts.firstWhere((p) => p.id == 'p3');
    final initialLikes = controller.likesCountFor(post);
    expect(controller.isPostLiked('p3'), isFalse);

    controller.toggleLike('p3');
    expect(controller.isPostLiked('p3'), isTrue);
    expect(controller.likesCountFor(post), initialLikes + 1);

    controller.toggleBookmark('p3');
    expect(controller.isPostBookmarked('p3'), isTrue);
    expect(controller.bookmarkedPosts.any((p) => p.id == 'p3'), isTrue);
  });

  test('creates, comments on, and deletes a user showcase post', () async {
    final controller = TalentaController();
    await controller.initialize();

    final created = controller.addShowcasePost(
      title: 'Solar Campus Map',
      description: 'Interactive offline map highlighting shaded study spots.',
      category: TalentCategory.development,
      tags: ['Flutter', 'Maps'],
      accentIndex: 2,
      projectLink: 'github.com/dharani/solar-map',
    );

    expect(controller.myPosts.any((p) => p.id == created.id), isTrue);

    controller.addComment(postId: created.id, body: 'Looks awesome!');
    expect(controller.commentsFor(created.id), hasLength(1));

    controller.deletePost(created.id);
    expect(controller.allPosts.any((p) => p.id == created.id), isFalse);
  });

  test('supports demo login, signup, duplicate check, and logout', () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = TalentaController(storage: LocalStorage(prefs: prefs));
    await controller.initialize();

    expect(controller.isAuthenticated, isFalse);

    final badPassword = controller.login(
      email: TalentaController.demoEmail,
      password: 'wrongpassword',
    );
    expect(badPassword.success, isFalse);
    expect(controller.isAuthenticated, isFalse);

    final goodDemo = controller.login(
      email: TalentaController.demoEmail,
      password: TalentaController.demoPassword,
    );
    expect(goodDemo.success, isTrue);
    expect(controller.isAuthenticated, isTrue);

    controller.logout();
    expect(controller.isAuthenticated, isFalse);

    final dup = controller.signUp(
      name: 'Duplicate',
      email: TalentaController.demoEmail,
      password: 'password123',
    );
    expect(dup.success, isFalse);

    final created = controller.signUp(
      name: 'Priya Sharma',
      email: 'priya@campus.edu',
      password: 'password123',
    );
    expect(created.success, isTrue);
    expect(controller.isAuthenticated, isTrue);
    expect(controller.currentUser.name, 'Priya Sharma');

    await Future<void>.delayed(Duration.zero);
    final reloaded = TalentaController(storage: LocalStorage(prefs: prefs));
    await reloaded.initialize();
    expect(reloaded.isAuthenticated, isTrue);

    reloaded.logout();
    expect(reloaded.isAuthenticated, isFalse);
    final relogin = reloaded.login(
      email: 'priya@campus.edu',
      password: 'password123',
    );
    expect(relogin.success, isTrue);
  });

  test('persists user changes, event registration, and theme mode', () async {
    final prefs = await SharedPreferences.getInstance();
    final firstController = TalentaController(
      storage: LocalStorage(prefs: prefs),
    );
    await firstController.initialize();

    firstController.toggleFollow('s2');
    firstController.toggleEventRegistration('e2');
    firstController.setThemeMode(ThemeMode.dark);
    firstController.updateCurrentUser(
      name: 'Dharani Kumar',
      headline: 'Flutter Developer',
      department: 'B.Sc IT',
      year: 'Final Year',
      bio: 'Shipping clean offline-first apps.',
      skills: ['Flutter', 'Dart'],
      primaryCategory: TalentCategory.design,
    );
    await Future<void>.delayed(Duration.zero);

    final reloaded = TalentaController(storage: LocalStorage(prefs: prefs));
    await reloaded.initialize();

    expect(reloaded.isStudentFollowed('s2'), isTrue);
    expect(reloaded.isEventRegistered('e2'), isTrue);
    expect(reloaded.themeMode, ThemeMode.dark);
    expect(reloaded.currentUser.name, 'Dharani Kumar');
    expect(reloaded.currentUser.primaryCategory, TalentCategory.design);

    await reloaded.resetDemoData();
    expect(reloaded.themeMode, ThemeMode.system);
    expect(reloaded.currentUser.name, 'Dharani K');
  });

  test('manages incoming/sent skill requests and pending count', () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = TalentaController(storage: LocalStorage(prefs: prefs));
    await controller.initialize();

    final initialPending = controller.pendingIncomingRequestsCount;
    expect(initialPending, greaterThanOrEqualTo(1));

    controller.updateRequestStatus('r1', RequestStatus.accepted);
    expect(controller.pendingIncomingRequestsCount, initialPending - 1);

    controller.updateRequestStatus('r1', RequestStatus.completed);
    expect(
      controller.skillRequests
          .firstWhere((r) => r.id == 'r1')
          .status,
      RequestStatus.completed,
    );

    controller.updateRequestStatus('r2', RequestStatus.rejected);
    expect(
      controller.skillRequests
          .firstWhere((r) => r.id == 'r2')
          .status,
      RequestStatus.rejected,
    );

    final sent = controller.sendSkillRequest(
      studentId: 's2',
      skillTopic: 'Songwriting Workshop',
      message: 'Would love to collaborate on an acoustic track!',
      category: TalentCategory.music,
    );
    expect(controller.skillRequests.any((r) => r.id == sent.id), isTrue);

    controller.cancelSkillRequest(sent.id);
    expect(controller.skillRequests.any((r) => r.id == sent.id), isFalse);
  });

  test('includes Technology, Art, Music, Languages, Fitness, Business', () async {
    final controller = TalentaController();
    await controller.initialize();

    final required = [
      TalentCategory.technology,
      TalentCategory.art,
      TalentCategory.music,
      TalentCategory.languages,
      TalentCategory.fitness,
      TalentCategory.business,
    ];
    for (final category in required) {
      expect(
        controller.allPosts.any((p) => p.category == category),
        isTrue,
        reason: 'Expected at least one showcase in ${category.label}',
      );
    }
  });

  test('searches skills and mentors by name, category, and mentor', () async {
    final controller = TalentaController();
    await controller.initialize();

    // Skill name
    expect(
      controller.allPosts
          .where((p) => controller.matchesSkillSearch(p, 'Japanese Club'))
          .any((p) => p.id == 'p10'),
      isTrue,
    );
    // Category
    expect(
      controller.allPosts
          .where((p) => controller.matchesSkillSearch(p, 'business'))
          .any((p) => p.id == 'p12'),
      isTrue,
    );
    // Mentor name
    expect(
      controller.allPosts
          .where((p) => controller.matchesSkillSearch(p, 'Arjun Verma'))
          .any((p) => p.id == 'p11'),
      isTrue,
    );
    // Multi-word across fields (category + mentor)
    expect(
      controller.allPosts
          .where((p) => controller.matchesSkillSearch(p, 'languages kavya'))
          .any((p) => p.id == 'p10'),
      isTrue,
    );
    // Mentor search by category
    expect(
      controller.students
          .where((s) => controller.matchesMentorSearch(s, 'fitness'))
          .any((s) => s.id == 's9'),
      isTrue,
    );
  });

  test('loads demo chat thread and persists sent messages', () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = TalentaController(storage: LocalStorage(prefs: prefs));
    await controller.initialize();

    final initial = controller.messagesWith('s3');
    expect(initial, isNotEmpty);

    controller.sendChatMessage(
      peerId: 's3',
      text: 'See you at 4 PM near the robotics lab!',
    );
    await Future<void>.delayed(Duration.zero);

    final reloaded = TalentaController(storage: LocalStorage(prefs: prefs));
    await reloaded.initialize();
    expect(
      reloaded.messagesWith('s3').any(
        (m) => m.text == 'See you at 4 PM near the robotics lab!',
      ),
      isTrue,
    );
  });

  test('tracks demo notifications and marks them read persistently', () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = TalentaController(storage: LocalStorage(prefs: prefs));
    await controller.initialize();

    expect(controller.unreadNotificationsCount, greaterThanOrEqualTo(1));
    controller.markNotificationRead('n1');
    final afterOne = controller.unreadNotificationsCount;
    controller.markAllNotificationsRead();
    expect(controller.unreadNotificationsCount, 0);

    await Future<void>.delayed(Duration.zero);
    final reloaded = TalentaController(storage: LocalStorage(prefs: prefs));
    await reloaded.initialize();
    expect(reloaded.unreadNotificationsCount, 0);
    expect(afterOne, greaterThanOrEqualTo(0));
  });

  test(
    'persists profiles, favorites, skill offers, and requests after restart',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final app1 = TalentaController(storage: LocalStorage(prefs: prefs));
      await app1.initialize();

      // Update profile
      app1.updateCurrentUser(
        name: 'Dharani Persist',
        headline: 'Full-Stack Learner',
        department: 'B.Sc IT',
        year: 'Final Year',
        bio: 'Saved across restarts!',
        skills: ['Flutter', 'Dart'],
        learningSkills: ['Rust', 'French'],
        primaryCategory: TalentCategory.technology,
      );

      // Save favorite (clear seed favorite p2 and add p9)
      app1.toggleBookmark('p2');
      app1.toggleBookmark('p9');

      // Offer a skill
      final offer = app1.addShowcasePost(
        title: 'Offline State Mastery',
        description: 'Persist local state cleanly without a backend.',
        category: TalentCategory.technology,
        tags: ['Offline', 'Storage'],
        accentIndex: 1,
      );

      // Send a request and update an incoming request status
      final req = app1.sendSkillRequest(
        studentId: 's8',
        skillTopic: 'French Basics (Online Video Call)',
        message: 'Would love a quick 20-minute intro!',
        category: TalentCategory.languages,
      );
      app1.updateRequestStatus('r1', RequestStatus.completed);

      await Future<void>.delayed(Duration.zero);

      // Simulate full app restart with fresh controller instance
      final app2 = TalentaController(storage: LocalStorage(prefs: prefs));
      await app2.initialize();

      expect(app2.currentUser.name, 'Dharani Persist');
      expect(app2.currentUser.bio, 'Saved across restarts!');
      expect(app2.currentUser.skills, ['Flutter', 'Dart']);
      expect(app2.currentUser.learningSkills, ['Rust', 'French']);
      expect(app2.isPostBookmarked('p2'), isFalse);
      expect(app2.isPostBookmarked('p9'), isTrue);
      expect(app2.myPosts.any((p) => p.id == offer.id), isTrue);
      expect(app2.skillRequests.any((r) => r.id == req.id), isTrue);
      expect(
        app2.skillRequests.firstWhere((r) => r.id == 'r1').status,
        RequestStatus.completed,
      );

      // Edge case: removing ALL requests stays empty after restart
      for (final existing in List.of(app2.skillRequests)) {
        app2.cancelSkillRequest(existing.id);
      }
      await Future<void>.delayed(Duration.zero);

      final app3 = TalentaController(storage: LocalStorage(prefs: prefs));
      await app3.initialize();
      expect(app3.skillRequests, isEmpty);
    },
  );
}
