import 'package:material_ui/material_ui.dart';

import '../data/models/app_notification.dart';
import '../data/models/auth_account.dart';
import '../data/models/chat_message.dart';
import '../data/models/showcase_comment.dart';
import '../data/models/showcase_post.dart';
import '../data/models/skill_request.dart';
import '../data/models/student_profile.dart';
import '../data/models/talent_category.dart';
import '../data/models/talent_event.dart';
import '../data/seed/seed_data.dart';
import '../data/storage/local_storage.dart';

class TalentaController extends ChangeNotifier {
  TalentaController({LocalStorage? storage})
    : _storage = storage ?? LocalStorage() {
    _resetToSeedInMemory();
  }

  static const String demoEmail = 'demo@talenta.app';
  static const String demoPassword = 'talenta123';

  static const AuthAccount _demoAccount = AuthAccount(
    name: 'Dharani K',
    email: demoEmail,
    password: demoPassword,
  );

  final LocalStorage _storage;

  late StudentProfile _currentUser;
  late List<StudentProfile> _seedStudents;
  late List<ShowcasePost> _seedPosts;
  late List<ShowcaseComment> _seedComments;
  late List<TalentEvent> _seedEvents;

  List<ShowcasePost> _customPosts = [];
  Set<String> _deletedPostIds = {};
  Set<String> _likedPostIds = {};
  Set<String> _bookmarkedPostIds = {};
  Set<String> _followedStudentIds = {};
  Set<String> _registeredEventIds = {};
  List<ShowcaseComment> _customComments = [];
  ThemeMode _themeMode = ThemeMode.system;
  bool _isAuthenticated = false;
  String? _activeEmail;
  List<AuthAccount> _registeredAccounts = [];
  List<SkillRequest> _skillRequests = [];
  List<ChatMessage> _chatMessages = [];
  late List<AppNotification> _seedNotifications;
  Set<String> _readNotificationIds = {};

  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;
  StudentProfile get currentUser => _currentUser;
  ThemeMode get themeMode => _themeMode;
  bool get isAuthenticated => _isAuthenticated;
  String? get activeEmail => _activeEmail;
  List<SkillRequest> get skillRequests {
    final sorted = List<SkillRequest>.from(_skillRequests)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  int get pendingIncomingRequestsCount => _skillRequests
      .where(
        (r) =>
            r.direction == RequestDirection.incoming &&
            r.status == RequestStatus.pending,
      )
      .length;

  void _resetToSeedInMemory() {
    _currentUser = SeedData.defaultCurrentUser;
    _seedStudents = SeedData.students;
    _seedPosts = SeedData.posts;
    _seedComments = SeedData.comments;
    _seedEvents = SeedData.events;
    _customPosts = [];
    _deletedPostIds = {};
    _likedPostIds = {'p1'};
    _bookmarkedPostIds = {'p2'};
    _followedStudentIds = {'s1', 's5'};
    _registeredEventIds = {'e1'};
    _customComments = [];
    _themeMode = ThemeMode.system;
    _isAuthenticated = false;
    _activeEmail = null;
    _registeredAccounts = [_demoAccount];
    _skillRequests = List<SkillRequest>.from(SeedData.requests);
    _chatMessages = List<ChatMessage>.from(SeedData.chatMessages);
    _seedNotifications = SeedData.notifications;
    _readNotificationIds = {
      for (final n in _seedNotifications)
        if (n.isRead) n.id,
    };
  }

  Future<void> initialize() async {
    final snapshot = await _storage.load();
    final hasSavedData =
        snapshot.currentUser != null ||
        snapshot.customPosts.isNotEmpty ||
        snapshot.deletedPostIds.isNotEmpty ||
        snapshot.likedPostIds.isNotEmpty ||
        snapshot.bookmarkedPostIds.isNotEmpty ||
        snapshot.followedStudentIds.isNotEmpty ||
        snapshot.registeredEventIds.isNotEmpty ||
        snapshot.customComments.isNotEmpty ||
        snapshot.themeMode != ThemeMode.system ||
        snapshot.isAuthenticated ||
        snapshot.registeredAccounts.isNotEmpty ||
        snapshot.skillRequests.isNotEmpty ||
        snapshot.chatMessages.isNotEmpty ||
        snapshot.readNotificationIds.isNotEmpty;

    if (hasSavedData) {
      _currentUser = snapshot.currentUser ?? SeedData.defaultCurrentUser;
      _customPosts = List<ShowcasePost>.from(snapshot.customPosts);
      _deletedPostIds = Set<String>.from(snapshot.deletedPostIds);
      _likedPostIds = Set<String>.from(snapshot.likedPostIds);
      _bookmarkedPostIds = Set<String>.from(snapshot.bookmarkedPostIds);
      _followedStudentIds = Set<String>.from(snapshot.followedStudentIds);
      _registeredEventIds = Set<String>.from(snapshot.registeredEventIds);
      _customComments = List<ShowcaseComment>.from(snapshot.customComments);
      _themeMode = snapshot.themeMode;
      _isAuthenticated = snapshot.isAuthenticated;
      _activeEmail = snapshot.activeEmail;
      _registeredAccounts = snapshot.registeredAccounts.isEmpty
          ? [_demoAccount]
          : List<AuthAccount>.from(snapshot.registeredAccounts);
      if (!_registeredAccounts.any(
        (a) => a.email.toLowerCase() == demoEmail,
      )) {
        _registeredAccounts.insert(0, _demoAccount);
      }
      _skillRequests = snapshot.skillRequests.isEmpty
          ? List<SkillRequest>.from(SeedData.requests)
          : List<SkillRequest>.from(snapshot.skillRequests);
      _chatMessages = snapshot.chatMessages.isEmpty
          ? List<ChatMessage>.from(SeedData.chatMessages)
          : List<ChatMessage>.from(snapshot.chatMessages);
      if (snapshot.readNotificationIds.isNotEmpty) {
        _readNotificationIds = Set<String>.from(snapshot.readNotificationIds);
      }
    }

    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _persist() {
    return _storage.save(
      PersistedTalentaState(
        currentUser: _currentUser,
        customPosts: _customPosts,
        deletedPostIds: _deletedPostIds,
        likedPostIds: _likedPostIds,
        bookmarkedPostIds: _bookmarkedPostIds,
        followedStudentIds: _followedStudentIds,
        registeredEventIds: _registeredEventIds,
        customComments: _customComments,
        themeMode: _themeMode,
        isAuthenticated: _isAuthenticated,
        activeEmail: _activeEmail,
        registeredAccounts: _registeredAccounts,
        skillRequests: _skillRequests,
        chatMessages: _chatMessages,
        readNotificationIds: _readNotificationIds,
      ),
    );
  }

  // --- Demo Notifications ---

  List<AppNotification> get notifications {
    final items = _seedNotifications
        .map((n) => n.copyWith(isRead: _readNotificationIds.contains(n.id)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  int get unreadNotificationsCount =>
      notifications.where((n) => !n.isRead).length;

  void markNotificationRead(String id) {
    if (_readNotificationIds.add(id)) {
      notifyListeners();
      _persist();
    }
  }

  void markAllNotificationsRead() {
    var changed = false;
    for (final n in _seedNotifications) {
      if (_readNotificationIds.add(n.id)) {
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
      _persist();
    }
  }

  // --- Local Demo Chat ---

  List<ChatMessage> messagesWith(String peerId) {
    final thread = _chatMessages.where((m) => m.peerId == peerId).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return thread;
  }

  ChatMessage sendChatMessage({required String peerId, required String text}) {
    final message = ChatMessage(
      id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
      peerId: peerId,
      text: text.trim(),
      isFromMe: true,
      sentAt: DateTime.now(),
    );
    _chatMessages.add(message);
    notifyListeners();
    _persist();
    return message;
  }

  // --- Skill & Collaboration Requests ---

  SkillRequest sendSkillRequest({
    required String studentId,
    required String skillTopic,
    required String message,
    required TalentCategory category,
  }) {
    final request = SkillRequest(
      id: 'req_${DateTime.now().microsecondsSinceEpoch}',
      studentId: studentId,
      skillTopic: skillTopic.trim(),
      message: message.trim(),
      category: category,
      direction: RequestDirection.sent,
      createdAt: DateTime.now(),
    );
    _skillRequests.insert(0, request);
    notifyListeners();
    _persist();
    return request;
  }

  void updateRequestStatus(String requestId, RequestStatus status) {
    final index = _skillRequests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;
    _skillRequests[index] = _skillRequests[index].copyWith(status: status);
    notifyListeners();
    _persist();
  }

  void cancelSkillRequest(String requestId) {
    _skillRequests.removeWhere((r) => r.id == requestId);
    notifyListeners();
    _persist();
  }

  // --- Demo Authentication ---

  AuthResult login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final matched = _registeredAccounts.where(
      (a) => a.email.toLowerCase() == normalizedEmail,
    );

    if (matched.isEmpty) {
      return const AuthResult.error(
        'No account found for that email. Try Sign Up or use the demo account.',
      );
    }

    final account = matched.first;
    if (account.password != password) {
      return const AuthResult.error(
        'Incorrect password. Please try again or tap Forgot Password?',
      );
    }

    _isAuthenticated = true;
    _activeEmail = account.email;
    if (account.email.toLowerCase() != demoEmail &&
        _currentUser.name != account.name) {
      _currentUser = _currentUser.copyWith(name: account.name);
    }
    notifyListeners();
    if (rememberMe) {
      _persist();
    }
    return const AuthResult.ok();
  }

  AuthResult signUp({
    required String name,
    required String email,
    required String password,
  }) {
    final trimmedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();

    final exists = _registeredAccounts.any(
      (a) => a.email.toLowerCase() == normalizedEmail,
    );
    if (exists) {
      return const AuthResult.error(
        'An account with this email already exists. Try logging in instead.',
      );
    }

    final account = AuthAccount(
      name: trimmedName,
      email: normalizedEmail,
      password: password,
    );
    _registeredAccounts.add(account);
    _currentUser = _currentUser.copyWith(name: trimmedName);
    _isAuthenticated = true;
    _activeEmail = account.email;
    notifyListeners();
    _persist();
    return const AuthResult.ok();
  }

  void loginWithDemoAccount() {
    _isAuthenticated = true;
    _activeEmail = _demoAccount.email;
    notifyListeners();
    _persist();
  }

  void logout() {
    _isAuthenticated = false;
    _activeEmail = null;
    notifyListeners();
    _persist();
  }

  // --- Queries ---

  List<StudentProfile> get students => List.unmodifiable(_seedStudents);

  StudentProfile studentById(String id) {
    if (id == _currentUser.id) return _currentUser;
    return _seedStudents.firstWhere(
      (s) => s.id == id,
      orElse: () => _currentUser,
    );
  }

  List<ShowcasePost> get allPosts {
    final combined = <ShowcasePost>[
      ..._customPosts,
      ..._seedPosts,
    ].where((p) => !_deletedPostIds.contains(p.id)).toList();
    combined.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return combined;
  }

  List<ShowcasePost> get featuredPosts =>
      allPosts.where((p) => p.isFeatured).toList();

  List<ShowcasePost> get myPosts =>
      allPosts.where((p) => p.authorId == _currentUser.id).toList();

  List<ShowcasePost> get bookmarkedPosts =>
      allPosts.where((p) => _bookmarkedPostIds.contains(p.id)).toList();

  List<ShowcasePost> postsByAuthor(String authorId) =>
      allPosts.where((p) => p.authorId == authorId).toList();

  /// Matches a skill card against [query] across skill name, category label/name,
  /// mentor name, tags, and description (supporting multi-word queries).
  bool matchesSkillSearch(ShowcasePost post, String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    final terms = normalized
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final mentor = studentById(post.authorId);
    final haystack = [
      post.title,
      post.category.label,
      post.category.name,
      mentor.name,
      mentor.department,
      post.description,
      ...post.tags,
    ].join(' ').toLowerCase();
    return terms.every(haystack.contains);
  }

  /// Matches a mentor profile against [query] across mentor name, primary
  /// category, skills, headline, and department (supporting multi-word queries).
  bool matchesMentorSearch(StudentProfile student, String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    final terms = normalized
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();
    final haystack = [
      student.name,
      student.primaryCategory.label,
      student.primaryCategory.name,
      student.headline,
      student.department,
      ...student.skills,
    ].join(' ').toLowerCase();
    return terms.every(haystack.contains);
  }

  List<TalentEvent> get events => List.unmodifiable(_seedEvents);

  List<TalentEvent> get registeredEvents =>
      _seedEvents.where((e) => _registeredEventIds.contains(e.id)).toList();

  bool isPostLiked(String postId) => _likedPostIds.contains(postId);

  bool isPostBookmarked(String postId) => _bookmarkedPostIds.contains(postId);

  bool isStudentFollowed(String studentId) =>
      _followedStudentIds.contains(studentId);

  bool isEventRegistered(String eventId) =>
      _registeredEventIds.contains(eventId);

  bool isOwnPost(ShowcasePost post) => post.authorId == _currentUser.id;

  int likesCountFor(ShowcasePost post) {
    final seedHadLike = post.id == 'p1';
    final currentlyLiked = isPostLiked(post.id);
    if (seedHadLike) {
      return currentlyLiked ? post.likesCount : (post.likesCount - 1);
    }
    return currentlyLiked ? (post.likesCount + 1) : post.likesCount;
  }

  int followersCountFor(StudentProfile student) {
    if (student.isCurrentUser) return student.followersCount;
    final seedFollowed = student.id == 's1' || student.id == 's5';
    final currentlyFollowed = isStudentFollowed(student.id);
    if (seedFollowed) {
      return currentlyFollowed
          ? student.followersCount
          : (student.followersCount - 1);
    }
    return currentlyFollowed
        ? (student.followersCount + 1)
        : student.followersCount;
  }

  int registeredCountFor(TalentEvent event) {
    final seedRegistered = event.id == 'e1';
    final currentlyRegistered = isEventRegistered(event.id);
    if (seedRegistered) {
      return currentlyRegistered
          ? event.registeredCount
          : (event.registeredCount - 1);
    }
    return currentlyRegistered
        ? (event.registeredCount + 1)
        : event.registeredCount;
  }

  List<ShowcaseComment> commentsFor(String postId) {
    final merged = [
      ..._seedComments.where((c) => c.postId == postId),
      ..._customComments.where((c) => c.postId == postId),
    ];
    merged.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return merged;
  }

  int get totalMyLikes {
    var total = 0;
    for (final post in myPosts) {
      total += likesCountFor(post);
    }
    return total;
  }

  // --- Mutations ---

  void toggleLike(String postId) {
    if (!_likedPostIds.remove(postId)) {
      _likedPostIds.add(postId);
    }
    notifyListeners();
    _persist();
  }

  void toggleBookmark(String postId) {
    if (!_bookmarkedPostIds.remove(postId)) {
      _bookmarkedPostIds.add(postId);
    }
    notifyListeners();
    _persist();
  }

  void toggleFollow(String studentId) {
    if (studentId == _currentUser.id) return;
    if (!_followedStudentIds.remove(studentId)) {
      _followedStudentIds.add(studentId);
    }
    notifyListeners();
    _persist();
  }

  void toggleEventRegistration(String eventId) {
    if (!_registeredEventIds.remove(eventId)) {
      _registeredEventIds.add(eventId);
    }
    notifyListeners();
    _persist();
  }

  ShowcasePost addShowcasePost({
    required String title,
    required String description,
    required TalentCategory category,
    required List<String> tags,
    required int accentIndex,
    String? projectLink,
  }) {
    final post = ShowcasePost(
      id: 'user_${DateTime.now().microsecondsSinceEpoch}',
      authorId: _currentUser.id,
      title: title.trim(),
      description: description.trim(),
      category: category,
      tags: tags.where((t) => t.trim().isNotEmpty).toList(),
      accentIndex: accentIndex,
      createdAt: DateTime.now(),
      likesCount: 0,
      projectLink: projectLink?.trim().isEmpty == true
          ? null
          : projectLink?.trim(),
    );
    _customPosts.insert(0, post);
    notifyListeners();
    _persist();
    return post;
  }

  void deletePost(String postId) {
    _customPosts.removeWhere((p) => p.id == postId);
    _deletedPostIds.add(postId);
    _likedPostIds.remove(postId);
    _bookmarkedPostIds.remove(postId);
    _customComments.removeWhere((c) => c.postId == postId);
    notifyListeners();
    _persist();
  }

  void addComment({required String postId, required String body}) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return;

    final comment = ShowcaseComment(
      id: 'cmt_${DateTime.now().microsecondsSinceEpoch}',
      postId: postId,
      authorName: _currentUser.name,
      authorInitials: _currentUser.initials,
      body: trimmed,
      createdAt: DateTime.now(),
    );
    _customComments.add(comment);
    notifyListeners();
    _persist();
  }

  void updateCurrentUser({
    required String name,
    required String headline,
    required String department,
    required String year,
    required String bio,
    required List<String> skills,
    List<String>? learningSkills,
    required TalentCategory primaryCategory,
  }) {
    _currentUser = _currentUser.copyWith(
      name: name.trim(),
      headline: headline.trim(),
      department: department.trim(),
      year: year.trim(),
      bio: bio.trim(),
      skills: skills.where((s) => s.trim().isNotEmpty).toList(),
      learningSkills: learningSkills
          ?.where((s) => s.trim().isNotEmpty)
          .toList(),
      primaryCategory: primaryCategory,
    );
    notifyListeners();
    _persist();
  }

  void cycleCurrentUserAvatarTheme() {
    _currentUser = _currentUser.copyWith(
      accentIndex: (_currentUser.accentIndex + 1) % 8,
    );
    notifyListeners();
    _persist();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    _persist();
  }

  Future<void> resetDemoData() async {
    final keepSignedIn = _isAuthenticated;
    final keepEmail = _activeEmail;
    _resetToSeedInMemory();
    _isAuthenticated = keepSignedIn;
    _activeEmail = keepEmail;
    await _storage.clear();
    if (_isAuthenticated) {
      await _persist();
    }
    notifyListeners();
  }
}

class TalentaScope extends InheritedNotifier<TalentaController> {
  const TalentaScope({
    super.key,
    required TalentaController controller,
    required super.child,
  }) : super(notifier: controller);

  static TalentaController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TalentaScope>();
    assert(scope != null, 'TalentaScope not found in widget tree.');
    return scope!.notifier!;
  }
}
