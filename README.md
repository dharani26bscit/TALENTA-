# Talenta

Handling skill sharing through scattered calls or messages can cause delays and confusion. **Talenta** organizes skill-sharing opportunities, requests, and status updates in one place so community members can respond more efficiently.

Community members can post and discover skill-sharing opportunities, connect with relevant participants, and follow the status of each request.

---

## 1. Application Name

**Talenta**

## 2. Application ID

**`com.example.talenta`**

*(Verified from `Source-Code/android/app/build.gradle.kts`: `applicationId = "com.example.talenta"`, `namespace = "com.example.talenta"`.)*

## 3. Application Features

Implemented features in the current offline-first Flutter application:

- **Post Skill-Sharing Opportunities (`Create` tab)** — Publish opportunities with a title, category (`Technology`, `Art`, `Music`, `Languages`, `Fitness`, `Business`, and additional domains), description, optional tags, optional resource/demo link, and cover style. Includes a mode switcher to **Request a Skill** directly from the same screen.
- **Discover Available Opportunities (`Home` & `Explore` tabs)** — Browse featured and recent opportunities with category filters, multi-word search (matching skill names, categories, and participants), sorting (**Top Rated**, **Newest**, **Most Liked**, **A–Z**), and a toggleable **Grid / List** view.
- **Skill Opportunity Details & Learning Options** — View full description, rating, participant/mentor profile, tags, resource link, learning format options (**1-on-1 Skill Swap**, **Live Peer Session**, **Self-Paced Practice**), a validated **Request to Learn** form (preferred learning method + message), and local comments.
- **Connect with Relevant Participants** — Browse participants under **Explore → Mentors** (with sorting and follow/unfollow), inspect participant profiles, and exchange local demo messages in a clean **Chat** screen with quick-reply chips.
- **Manage Skill-Sharing Requests (`Requests` tab)** — View **Received** and **Sent** requests with a live pending badge on the navigation tab. Perform actions including **Accept**, **Reject**, **Mark Completed**, and **Cancel Request**, or create a new request with preferred learning method and message.
- **Track Request Status & Updates** — Filter requests by **All**, **Pending**, **Accepted**, **Rejected**, and **Completed** statuses with color-coded badges. Includes a **Dashboard** (`Skills Offered`, `Skills Learning`, `Active Requests`, `Completed Exchanges`, and exchange progress bars) and a **Notifications** screen with read/unread tracking (using local demo data).
- **Saved Opportunities & Favorites** — Favorite/bookmark skill opportunities from list or grid cards and manage them on the dedicated **Saved Skills** screen (with live count badge and **Clear all**).
- **Local Demo Authentication & Profile Management** — Email/password **Login** and **Sign Up** screens with show/hide password toggles, validation, forgot-password simulation dialog, demo account access (`demo@talenta.app` / `talenta123`), **Edit Profile** (name, bio, skills offered, skills learning, department/role metadata), light/dark/system theme switcher, and sign out.
- **Local Persistence (No Backend Yet)** — Profiles, favorites, skill offers, requests, statuses, chat messages, notification read states, accounts, and theme preferences persist locally on device via `shared_preferences`.
- **Additional Implemented Screen** — A **Community Events** view (`EventsScreen` / `EventDetailScreen`, accessible from the Home banner stat chip and Profile's Events tab) supporting local event registration toggles.

> **Current scope note:** Authentication, participant directory, ratings, notifications, and chat currently operate strictly with **local on-device demo data** (`shared_preferences`). There is no Firebase or remote server synchronization connected yet.

## 4. End Users

- **Skill Providers / Mentors** — Community members who post skill-sharing opportunities, review incoming requests, accept or reject them, and coordinate sessions.
- **Skill Seekers / Learners** — Community members who search and filter available opportunities, save favorites, submit structured learning requests, and follow each request's status.
- **Community Participants** — Members who both offer and request skills, track exchanges in the dashboard, view updates in notifications, and message connected participants.

## 5. Technical Flow

```text
App Launch (main.dart)
  └─ TalentaController.initialize()
       └─ LocalStorage.load() [shared_preferences key: talenta_app_state_v1]
            ├─ Restores saved JSON snapshot (or initializes demo SeedData on first launch)
            └─ TalentaScope (InheritedNotifier) provides reactive state across widget tree
                 │
                 ├─ Signed Out → AuthScreen (LoginScreen ⇄ SignupScreen)
                 │     ├─ Login / Sign Up / Demo Account → validates locally & persists session
                 │     └─ Transitions to MainShell
                 │
                 └─ Signed In → MainShell (5-tab floating NavigationBar)
                       ├─ Home (ShowcaseFeedScreen)
                       │     ├─ Shortcuts: Notifications, Saved Skills, Dashboard, Events
                       │     └─ Search, Skill Categories, Featured Skills, Latest Opportunities
                       ├─ Explore (ExploreScreen)
                       │     └─ Skills (Grid/List, Sort, Filter) | Mentors (Sort, Follow, Chat)
                       ├─ Create (CreateShowcaseScreen)
                       │     └─ Offer a Skill (publish) | Request a Skill (send request)
                       ├─ Requests (RequestsScreen) [live pending badge]
                       │     └─ Received | Sent · Filter: All/Pending/Accepted/Rejected/Completed
                       │          ├─ Actions: Accept, Reject, Complete, Cancel, New Request
                       │          └─ Connected Chat (ChatScreen)
                       └─ Profile (ProfileScreen)
                             └─ Edit Profile & Skills, Theme Mode, Offered/Saved/Events, Sign Out
```

Every state mutation on `TalentaController` notifies listeners immediately and writes the updated JSON snapshot to `shared_preferences` via `LocalStorage.save(...)`.

### Folder Structure

| Folder | Purpose |
|---|---|
| `Source-Code/` | Flutter application (`lib/`, `test/`, `android/`, `web/`, `pubspec.yaml`). Run all `flutter` commands here. |
| `apk/` | Release `.apk` artifacts copied after builds. |
| `assets/screenshots/` | Documentation screenshots. |
| `setup/` | Template tooling copied from `Common-Template`. |

## Setup & Running Locally

### Prerequisites
- Flutter SDK (`3.x` / Dart `3.14+` matching `pubspec.yaml`)
- Android Studio / Android SDK (for Android builds and emulators)
- Chrome (optional, for quick web preview)

### Installation & Run Commands

```powershell
cd Source-Code
flutter pub get

# Run on web (Chrome)
flutter run -d chrome --web-port=8080

# Run on a connected Android device or emulator
flutter run
```

### Demo Credentials
- **Email:** `demo@talenta.app`
- **Password:** `talenta123` (or click **Fill** / **Continue with Demo Account** on the Login screen)

### Analysis, Testing & Release Build

```powershell
cd Source-Code
flutter analyze
flutter test
flutter build apk --release
```
