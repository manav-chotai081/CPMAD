import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'routes/app_router.dart';
import 'state/campus_app_state.dart';
import 'theme/app_themes.dart';
import 'utils/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization notice: $e');
  }
  runApp(const CampusConnectApp());
}

class CampusConnectApp extends StatefulWidget {
  final CampusAppState? state;

  const CampusConnectApp({super.key, this.state});

  @override
  State<CampusConnectApp> createState() => _CampusConnectAppState();
}

class _CampusConnectAppState extends State<CampusConnectApp> {
  late CampusAppState _state;
  bool _isDarkMode = false;
  Locale _currentLocale = const Locale('en');

  @override
  void initState() {
    super.initState();
    _state = widget.state ?? CampusAppState();
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  void _setLocale(Locale newLocale) {
    setState(() {
      _currentLocale = newLocale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusConnect',
      debugShowCheckedModeBanner: false,
      locale: _currentLocale,
      supportedLocales: const [
        Locale('en', ''),
        Locale('es', ''),
        Locale('hi', ''),
      ],
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      initialRoute: AppRouter.splash,
      onGenerateRoute: (settings) => AppRouter.onGenerateRoute(
        settings,
        state: _state,
        onToggleTheme: _toggleTheme,
        isDarkMode: _isDarkMode,
        onLocaleChange: _setLocale,
        currentLocale: _currentLocale,
      ),
    );
  }
}
