# CampusConnect – Student Event & Notes Hub

A multi-platform campus utility application built using Flutter and Firebase for students to browse campus events, RSVP, organize personal study notes, and synchronize data in real-time.

---

## 🏗️ Architecture Overview

The application follows the **Repository & Notifier Architecture** with clean separation of concerns:

```
+-------------------------------------------------------------------------+
|                              PRESENTATION                               |
|   +-------------------+  +--------------------+  +------------------+   |
|   |   HomeHubScreen   |  | CreateEventScreen  |  | SettingsScreen   |   |
|   | (CustomScrollView)|  | (Form & Validation)|  | (Clear & Themes) |   |
|   +-------------------+  +--------------------+  +------------------+   |
|   | EventDetailScreen |  | NoteEditorScreen   |  | SkeletonLoader   |   |
|   |  (Hero Animation) |  | (Auto-save Indicator) EmptyStateWidget   |   |
|   +-------------------+  +--------------------+  +------------------+   |
+------------------------------------+------------------------------------+
                                     |
                                     v
+------------------------------------+------------------------------------+
|                         STATE MANAGEMENT                                |
|                        CampusAppState                                   |
|      (ChangeNotifier - Central Reactive Event & Notes Store)            |
+------------------------------------+------------------------------------+
                                     |
             +-----------------------+-----------------------+
             v                                               v
+-----------------------------+               +-----------------------------+
|        LOCAL STORAGE        |               |      REMOTE SERVICES        |
|     LocalStorageService     |               |  RealtimeEventService (FS)  |
| - SharedPreferences (RSVP)  |               |  CampusApiService (REST)    |
| - campus_connect_notes.json |               | - Cloud Firestore Stream    |
| - Clear Data Controller     |               | - Optimistic Conflict Queue |
+-----------------------------+               +-----------------------------+
```

---

## 🎯 Internal Assessment Task Features (CO1 - CO5)

### Task 1: Setup & Dart Core (CO1, CO2)
- Clean directory structure (`models/`, `screens/`, `services/`, `state/`, `theme/`, `utils/`, `widgets/`).
- `Event` and `Note` model classes with `toMap()`, `fromMap()`, and value equality operator overloading (`==` and `hashCode`).
- Reusable extension methods for human-friendly date formatting and query search helpers.
- Light and Dark Material 3 theme configurations with an animated splash screen.

### Task 2: Widgets, Forms & State (CO3)
- Rich `EventCard` with visual state transitions (Category color badges, ATTENDING indicator chip).
- `CreateEventScreen` with comprehensive form validation, date and time pickers, and gallery poster picker.
- `NoteEditorScreen` featuring live character count counter and debounce auto-save indication.
- Reactive category filtering using `FilterChip` widgets without full-screen redraws.

### Task 3: Navigation & Local Storage (CO3, CO4, CO5)
- Centralized `onGenerateRoute` named routing passing complex `Event` and `Note` arguments.
- Custom slide-fade page transition (`CustomPageRoute`) and `Hero` animations on event banners.
- Multi-tab navigation with `TabBar` and `TabBarView` (Upcoming / My Events / Personal Notes) and comprehensive `Drawer`.
- Dual persistence: RSVP statuses saved in `SharedPreferences` and notes persisted to `campus_connect_notes.json`.
- Multi-language localization supporting English, Spanish (`Español`), and Hindi (`हिन्दी`).

### Task 4: Layouts, API & Firebase (CO4, CO5)
- Complex home layout utilizing `CustomScrollView`, collapsible `SliverAppBar`, and `SliverPersistentHeader` sticky headers.
- Mixed presentation combining a responsive 2-column `SliverGrid` for real-time events and a `SliverList` for public REST API events.
- Real-time `StreamBuilder` connected to Cloud Firestore (`campus_events` collection).
- Optimistic UI updates with offline conflict resolution queue and interactive network simulation toggle.

### Task 5: Finalisation & Deployment (CO2, CO5)
- Animated `SkeletonLoader` shimmering placeholders during API loading states.
- Clean `EmptyStateWidget` for unpopulated tabs with quick-action buttons.
- Profile & Settings screen with theme toggle, storage metrics, and "Clear Everything" feature.
- Production signed release APK build configuration.

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.12.0 or later)
- Android Studio or VS Code with Flutter extension
- Firebase project configured with Cloud Firestore

### Run Locally
```bash
# 1. Clone & enter project
cd campus_connect

# 2. Get dependencies
flutter pub get

# 3. Run on connected device or Chrome
flutter run
```

### Build Signed Release APK
```bash
flutter build apk --release
```
The output APK is located at: `build/app/outputs/flutter-apk/app-release.apk`.
