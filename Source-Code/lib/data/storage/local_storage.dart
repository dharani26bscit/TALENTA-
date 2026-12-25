import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_account.dart';
import '../models/chat_message.dart';
import '../models/showcase_comment.dart';
import '../models/showcase_post.dart';
import '../models/skill_request.dart';
import '../models/student_profile.dart';

class PersistedTalentaState {
  const PersistedTalentaState({
    this.currentUser,
    this.customPosts = const [],
    this.deletedPostIds = const {},
    this.likedPostIds = const {},
    this.bookmarkedPostIds = const {},
    this.followedStudentIds = const {},
    this.registeredEventIds = const {},
    this.customComments = const [],
    this.themeMode = ThemeMode.system,
    this.isAuthenticated = false,
    this.activeEmail,
    this.registeredAccounts = const [],
    this.skillRequests = const [],
    this.chatMessages = const [],
    this.readNotificationIds = const {},
    this.hasSkillRequests = false,
    this.hasChatMessages = false,
  });

  final StudentProfile? currentUser;
  final List<ShowcasePost> customPosts;
  final Set<String> deletedPostIds;
  final Set<String> likedPostIds;
  final Set<String> bookmarkedPostIds;
  final Set<String> followedStudentIds;
  final Set<String> registeredEventIds;
  final List<ShowcaseComment> customComments;
  final ThemeMode themeMode;
  final bool isAuthenticated;
  final String? activeEmail;
  final List<AuthAccount> registeredAccounts;
  final List<SkillRequest> skillRequests;
  final List<ChatMessage> chatMessages;
  final Set<String> readNotificationIds;
  final bool hasSkillRequests;
  final bool hasChatMessages;

  Map<String, dynamic> toJson() {
    return {
      'currentUser': currentUser?.toJson(),
      'customPosts': customPosts.map((p) => p.toJson()).toList(),
      'deletedPostIds': deletedPostIds.toList(),
      'likedPostIds': likedPostIds.toList(),
      'bookmarkedPostIds': bookmarkedPostIds.toList(),
      'followedStudentIds': followedStudentIds.toList(),
      'registeredEventIds': registeredEventIds.toList(),
      'customComments': customComments.map((c) => c.toJson()).toList(),
      'themeMode': themeMode.name,
      'isAuthenticated': isAuthenticated,
      'activeEmail': activeEmail,
      'registeredAccounts': registeredAccounts.map((a) => a.toJson()).toList(),
      'skillRequests': skillRequests.map((r) => r.toJson()).toList(),
      'chatMessages': chatMessages.map((m) => m.toJson()).toList(),
      'readNotificationIds': readNotificationIds.toList(),
    };
  }

  factory PersistedTalentaState.fromJson(Map<String, dynamic> json) {
    final userMap = json['currentUser'];
    return PersistedTalentaState(
      currentUser: userMap is Map<String, dynamic>
          ? StudentProfile.fromJson(userMap)
          : null,
      customPosts: (json['customPosts'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ShowcasePost.fromJson)
          .toList(),
      deletedPostIds: (json['deletedPostIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toSet(),
      likedPostIds: (json['likedPostIds'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toSet(),
      bookmarkedPostIds:
          (json['bookmarkedPostIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toSet(),
      followedStudentIds:
          (json['followedStudentIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toSet(),
      registeredEventIds:
          (json['registeredEventIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toSet(),
      customComments: (json['customComments'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ShowcaseComment.fromJson)
          .toList(),
      themeMode: _parseThemeMode(json['themeMode'] as String?),
      isAuthenticated: json['isAuthenticated'] as bool? ?? false,
      activeEmail: json['activeEmail'] as String?,
      registeredAccounts:
          (json['registeredAccounts'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map(AuthAccount.fromJson)
              .toList(),
      skillRequests: (json['skillRequests'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SkillRequest.fromJson)
          .toList(),
      chatMessages: (json['chatMessages'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ChatMessage.fromJson)
          .toList(),
      readNotificationIds:
          (json['readNotificationIds'] as List<dynamic>? ?? const [])
              .map((e) => e.toString())
              .toSet(),
      hasSkillRequests: json.containsKey('skillRequests'),
      hasChatMessages: json.containsKey('chatMessages'),
    );
  }

  static ThemeMode _parseThemeMode(String? value) {
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }
}

class LocalStorage {
  LocalStorage({this._prefs});

  static const String stateKey = 'talenta_app_state_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<PersistedTalentaState?> load() async {
    final prefs = await _ensurePrefs();
    final raw = prefs.getString(stateKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return PersistedTalentaState.fromJson(decoded);
      }
    } catch (_) {
      // Fall back to clean seed state if local snapshot is corrupted.
    }
    return null;
  }

  Future<void> save(PersistedTalentaState state) async {
    final prefs = await _ensurePrefs();
    await prefs.setString(stateKey, jsonEncode(state.toJson()));
  }

  Future<void> clear() async {
    final prefs = await _ensurePrefs();
    await prefs.remove(stateKey);
  }
}
