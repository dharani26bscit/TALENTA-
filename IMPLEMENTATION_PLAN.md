# Talenta — Implementation Plan

## Goal

**App name:** Talenta (`com.example.talenta`)  
**Statement:** A student talent showcase & portfolio mobile app where college students discover peers, publish creative/technical showcase posts, register for campus competitions & events, and manage their own portfolio offline-first.  
**Outcome:** Opening the app lands on a rich, responsive Material 3 Showcase feed with curated student work, searchable talent profiles, interactive campus events, post creation, comments, bookmarks, follow/unfollow, profile/skills editing, and persistent light/dark theming — all stored locally on device with zero login wall.

## Screens & Bottom Navigation

Bottom navigation (`NavigationBar`, 4 tabs):
1. **Showcase** — Featured spotlight carousel, live search, category filter chips, trending & recent showcase posts (like, bookmark, comment count), and floating action button to publish a new showcase.
2. **Explore** — Discover student talents across departments with search, category filtering, follow/unfollow toggle, and quick metrics.
3. **Events** — Campus competitions, hackathons, workshops, and performances with All / Upcoming / Registered filters, seat indicators, and one-tap registration.
4. **Profile** — Current student's portfolio header, stats, Edit Profile & Skills sheet, Light/Dark/System theme selector, Reset Demo Data option, and tabs for My Showcases, Saved, and Registered Events.

Secondary / detail screens:
- **Showcase Detail** — Full artwork banner, creator card, tags, description, project link note, like/bookmark actions, delete action (for own posts), and live comment thread.
- **Create Showcase** — Form to publish a new showcase post (title, description, category, tags, banner style, optional link) with validation.
- **Talent Profile** — Student bio, department/year, skills chips, follow/unfollow button, follower stats, and that student's published showcases.
- **Event Detail** — Banner, schedule, venue, prize/highlights, attendee capacity bar, and register/unregister action.
- **Edit Profile Sheet** — Modal bottom sheet to update display name, headline, department, year, bio, and skill tags.

## Data Model & Local Persistence (Offline-First)

All data models are immutable Dart classes with `toJson()` / `fromJson()` serialization:
- `TalentCategory` — enum (`all`, `design`, `development`, `music`, `photography`, `aiMl`, `art`, `robotics`, `performing`) with label, icon, and gradient palette.
- `StudentProfile` — `id`, `name`, `headline`, `department`, `year`, `bio`, `skills`, `followersCount`, `accentIndex`, `isVerified`, `isCurrentUser`.
- `ShowcasePost` — `id`, `authorId`, `title`, `description`, `category`, `tags`, `accentIndex`, `createdAt`, `likesCount`, `projectLink`.
- `ShowcaseComment` — `id`, `postId`, `authorName`, `authorInitials`, `body`, `createdAt`.
- `TalentEvent` — `id`, `title`, `organizer`, `category`, `venue`, `dateTime`, `summary`, `prize`, `capacity`, `registeredCount`, `accentIndex`.

Persistence uses `shared_preferences` under a versioned JSON snapshot (`talenta_app_state_v1`) storing:
- Current user profile overrides
- User-created & deleted showcase posts
- Liked post IDs, bookmarked post IDs, followed student IDs, registered event IDs
- Comments added by the user (merged with seed comments)
- Theme mode (`system`, `light`, `dark`)

## Theme & Folder Structure

Material 3 light and dark themes (`lib/core/theme/app_theme.dart`):
- **Primary:** Indigo (`#4F46E5` light / `#818CF8` dark)
- **Secondary:** Warm Coral-Orange (`#F97316` light / `#FB923C` dark)
- **Tertiary:** Teal (`#0D9488` light / `#2DD4BF` dark)
- **Visuals:** Custom offline gradient + geometric pattern banners and monogram avatars so there are no broken network images and full offline reliability.

```text
Source-Code/lib/
  main.dart
  app.dart
  core/
    theme/
      app_colors.dart
      app_theme.dart
    utils/
      date_formatter.dart
  data/
    models/
      talent_category.dart
      student_profile.dart
      showcase_post.dart
      showcase_comment.dart
      talent_event.dart
    seed/
      seed_data.dart
    storage/
      local_storage.dart
  state/
    talenta_controller.dart
  widgets/
    category_chip_bar.dart
    gradient_banner.dart
    monogram_avatar.dart
    showcase_card.dart
    talent_card.dart
    event_card.dart
    empty_state_view.dart
  screens/
    main_shell.dart
    showcase/
      showcase_feed_screen.dart
      showcase_detail_screen.dart
      create_showcase_screen.dart
    explore/
      explore_screen.dart
      talent_profile_screen.dart
    events/
      events_screen.dart
      event_detail_screen.dart
    profile/
      profile_screen.dart
      edit_profile_sheet.dart
```

## Milestones

| Milestone | Deliverable | Planned Screenshot |
|---|---|---|
| M1 | Flutter scaffold, folder skeleton, Material 3 light/dark theme, models, seed data | `01-showcase-feed.png` |
| M2 | State controller & `shared_preferences` offline persistence + bottom navigation shell | `02-explore-talents.png` |
| M3 | Showcase feed, spotlight carousel, search/filter, detail screen, and comments | `03-showcase-detail.png` |
| M4 | Create Showcase flow with validation and own-post deletion | `04-create-showcase.png` |
| M5 | Explore talents, Talent Profile with follow/unfollow, Events list & detail with registration | `05-events-screen.png` |
| M6 | Profile screen (My Showcases, Saved, Registered), Edit Profile & Skills, theme toggle, tests | `06-profile-screen.png` |

## Verification

- `flutter analyze` — target: **0 errors, 0 warnings**
- `flutter test` — unit tests for serialization, `TalentaController` mutations/persistence, and widget tests covering navigation, filtering, creating a showcase, liking/bookmarking, event registration, and theme switching.
- Confirm `Common-Template/` remains completely unchanged.

## Risks & Notes

- **No network media:** All banners and avatars are rendered locally using gradients, icons, and geometric shapes so the app looks polished completely offline.
- **No external auth:** Single local student profile lets reviewers test every create/edit/save flow immediately without credentials.
- **Template intact:** `Common-Template/` is kept strictly read-only; all work happens inside `TALENTA-/`.
