import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'services/auth_state.dart';
import 'screens/home_page.dart';
import 'screens/products_page.dart';
import 'screens/services_page.dart';
import 'screens/cart_page.dart';
import 'screens/profile_page.dart';
import 'screens/sign_in_page.dart';
import 'screens/sign_up_page.dart';
import 'screens/account_page.dart';
import 'screens/edit_profile_page.dart';
import 'screens/wishlist_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initAuthListener();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color primaryWhite = Colors.white;
  static const Color secondaryNavyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jalaram Electric',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: primaryWhite,
          onPrimary: secondaryNavyBlue,
          secondary: secondaryNavyBlue,
          onSecondary: primaryWhite,
          surface: primaryWhite,
          onSurface: secondaryNavyBlue,
        ),
        scaffoldBackgroundColor: primaryWhite,
        appBarTheme: const AppBarTheme(
          backgroundColor: secondaryNavyBlue,
          foregroundColor: primaryWhite,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: secondaryNavyBlue,
            foregroundColor: primaryWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: primaryWhite,
          selectedItemColor: secondaryNavyBlue,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
        ),
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: const TextStyle(color: secondaryNavyBlue),
          floatingLabelStyle: const TextStyle(color: secondaryNavyBlue),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: secondaryNavyBlue),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: secondaryNavyBlue),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: secondaryNavyBlue),
          ),
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/products': (context) => const ProductsPage(),
        '/services': (context) => const ServicesPage(),
        '/cart': (context) => const CartPage(),
        '/profile': (context) => const ProfilePage(),
        '/signin': (context) => const SignInPage(),
        '/signup': (context) => const SignUpPage(),
        '/account': (context) => const AccountPage(),
        '/edit-profile': (context) => const EditProfilePage(),
        '/wishlist': (context) => const WishlistPage(),
      },
    );
  }
}
