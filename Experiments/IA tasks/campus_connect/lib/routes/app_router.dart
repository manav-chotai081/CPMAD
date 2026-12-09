import 'package:flutter/material.dart';
import '../models/event.dart';
import '../models/note.dart';
import '../screens/splash_screen.dart';
import '../screens/home_hub_screen.dart';
import '../screens/create_event_screen.dart';
import '../screens/note_editor_screen.dart';
import '../screens/event_detail_screen.dart';
import '../screens/settings_screen.dart';
import '../state/campus_app_state.dart';

class CustomPageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;

  CustomPageRoute({required this.child, super.settings})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            // Elegant slide-up + fade transition
            const begin = Offset(0.0, 0.08);
            const end = Offset.zero;
            final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: Curves.easeOutCubic));

            return SlideTransition(
              position: animation.drive(tween),
              child: FadeTransition(
                opacity: curve,
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 350),
        );
}

class AppRouter {
  static const String splash = '/';
  static const String home = '/home';
  static const String createEvent = '/create-event';
  static const String noteEditor = '/note-editor';
  static const String eventDetail = '/event-detail';
  static const String settingsRoute = '/settings';

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings, {
    required CampusAppState state,
    required VoidCallback onToggleTheme,
    required bool isDarkMode,
    required Function(Locale) onLocaleChange,
    required Locale currentLocale,
  }) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => SplashScreen(
            onToggleTheme: onToggleTheme,
            isDarkMode: isDarkMode,
            state: state,
          ),
          settings: settings,
        );

      case home:
        return CustomPageRoute(
          child: HomeHubScreen(
            onToggleTheme: onToggleTheme,
            isDarkMode: isDarkMode,
            state: state,
            onLocaleChange: onLocaleChange,
            currentLocale: currentLocale,
          ),
          settings: settings,
        );

      case createEvent:
        return CustomPageRoute(
          child: CreateEventScreen(
            onEventCreated: (newEvent) {
              state.addEvent(newEvent);
            },
          ),
          settings: settings,
        );

      case noteEditor:
        final existingNote = settings.arguments as Note?;
        return CustomPageRoute(
          child: NoteEditorScreen(
            note: existingNote,
            onSave: (savedNote) {
              state.saveNote(savedNote);
            },
          ),
          settings: settings,
        );

      case eventDetail:
        final event = settings.arguments as Event;
        return CustomPageRoute(
          child: EventDetailScreen(
            event: event,
            state: state,
          ),
          settings: settings,
        );

      case settingsRoute:
        return CustomPageRoute(
          child: SettingsScreen(
            state: state,
            onToggleTheme: onToggleTheme,
            isDarkMode: isDarkMode,
            onLocaleChange: onLocaleChange,
            currentLocale: currentLocale,
          ),
          settings: settings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Route Not Found')),
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
          settings: settings,
        );
    }
  }
}

