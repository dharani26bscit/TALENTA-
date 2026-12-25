# Talenta

A student talent showcase & portfolio app built with Flutter (Material 3, light + dark theme, offline-first).

> Built inside the college repository template layout (`Source-Code/`, `apk/`, `assets/`, `setup/`) while keeping `Common-Template/` untouched.

## Features

- **Showcase Feed** — Curated spotlight carousel, live search, category filter chips, like/bookmark toggles, and comment counts.
- **Create & Manage Showcases** — Live cover preview with 8 gradient themes, validation, tags, project link field, and own-post deletion.
- **Showcase Details & Comments** — Full presentation view with creator card, tags, appreciation count, and persistent comment thread.
- **Explore Talents** — Searchable student directory with department, skills, showcase metrics, follow/unfollow toggles, and full Talent Profile pages.
- **Campus Events** — Competitions, jams, and workshops with All / Upcoming / Joined filters, seat capacity bars, and one-tap registration.
- **My Portfolio (Profile)** — Personal stats, Edit Profile & Skills bottom sheet, Auto/Light/Dark theme switcher, tabs for Mine / Saved / Events, and Reset Demo Data.
- **Offline-First Persistence** — All changes persist locally on device with `shared_preferences`.

## Folder Structure

| Folder | Purpose |
|---|---|
| `Source-Code/` | Flutter application (run all `flutter` commands here). |
| `apk/` | Release `.apk` / `.aab` artifacts (when built). |
| `assets/screenshots/` | App screenshots in display order. |
| `setup/` | Template tooling copied from `Common-Template`. |

See [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) for architecture and milestones.

## Running Locally

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080   # web preview
flutter run                              # Android device / emulator
```

## Verification

```powershell
cd Source-Code
flutter analyze
flutter test
```
