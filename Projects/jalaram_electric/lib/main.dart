import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'services/app_settings.dart';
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
import 'screens/splash_page.dart';
import 'screens/welcome_page.dart';
import 'screens/email_verification_page.dart';
import 'screens/forgot_password_page.dart';
import 'screens/reset_password_page.dart';
import 'screens/categories_page.dart';
import 'screens/search_page.dart';
import 'screens/filter_sort_page.dart';
import 'screens/compare_page.dart';
import 'screens/address_management_page.dart';
import 'screens/checkout_page.dart';
import 'screens/payment_page.dart';
import 'screens/my_orders_page.dart';
import 'screens/notifications_page.dart';
import 'screens/contact_us_page.dart';
import 'screens/help_support_page.dart';
import 'screens/request_quote_page.dart';
import 'screens/product_reviews_page.dart';
import 'screens/about_us_page.dart';
import 'screens/policies_page.dart';
import 'screens/settings_page.dart';
import 'screens/admin/admin_shell_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await initAuthListener();
  } catch (e) {
    debugPrint('Firebase initialization skipped/failed: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static const Color primaryWhite = Colors.white;
  static const Color secondaryNavyBlue = Color(0xFF001F54);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) => ValueListenableBuilder<String>(
        valueListenable: appLanguage,
        builder: (context, lang, _) => MaterialApp(
          title: tr('app_title'),
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          darkTheme: ThemeData.dark(useMaterial3: true),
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
        '/splash': (context) => const SplashPage(),
        '/welcome': (context) => const WelcomePage(),
        '/verify-email': (context) => const EmailVerificationPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/reset-password': (context) => const ResetPasswordPage(),
        '/categories': (context) => const CategoriesPage(),
        '/search': (context) => const SearchPage(),
        '/filter': (context) => const FilterSortPage(),
        '/compare': (context) => const ComparePage(),
        '/addresses': (context) => const AddressManagementPage(),
        '/checkout': (context) => const CheckoutPage(),
        '/payment': (context) => const PaymentPage(),
        '/orders': (context) => const MyOrdersPage(),
        '/notifications': (context) => const NotificationsPage(),
        '/contact': (context) => const ContactUsPage(),
        '/help': (context) => const HelpSupportPage(),
        '/quote': (context) => const RequestQuotePage(),
        '/reviews': (context) => const ProductReviewsPage(),
        '/about': (context) => const AboutUsPage(),
        '/policies': (context) => const PoliciesPage(),
        '/settings': (context) => const SettingsPage(),
        '/admin': (context) => const AdminShellPage(),
      },
        ),
      ),
    );
  }
}
