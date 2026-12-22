import 'package:flutter/material.dart';
import '../services/auth_state.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const Color navyBlue = Color(0xFF001F54);

  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    if (isLoggedIn.value) {
      Navigator.pushReplacementNamed(context, '/');
    } else {
      Navigator.pushReplacementNamed(context, '/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: navyBlue.withValues(alpha: 0.2)),
              ),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 84,
                height: 84,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Jalaram Electric',
              style: TextStyle(
                color: navyBlue,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Quality Electricals & Lighting',
              style: TextStyle(
                color: navyBlue.withValues(alpha: 0.7),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(color: navyBlue),
          ],
        ),
      ),
    );
  }
}
