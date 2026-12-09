import 'package:flutter/material.dart';
import 'package:language_preference_app/screens/language_preference_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LanguagePreferenceApp());
}

class LanguagePreferenceApp extends StatelessWidget {
  const LanguagePreferenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Language Preference App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const LanguagePreferenceScreen(),
    );
  }
}
