import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'services/app_settings.dart';
import 'services/auth_state.dart';
import 'services/connectivity_service.dart';
import 'services/shop_state.dart';
import 'theme/app_theme.dart';
import 'screens/home_page.dart';
import 'screens/products_page.dart';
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
import 'screens/product_reviews_page.dart';
import 'screens/about_us_page.dart';
import 'screens/policies_page.dart';
import 'screens/settings_page.dart';
import 'screens/admin/admin_shell_page.dart';
import 'screens/faq_page.dart';
import 'screens/refund_status_page.dart';
import 'screens/offers_page.dart';
import 'screens/payment_failure_page.dart';
import 'screens/payment_retry_page.dart';
import 'screens/courier_shipment_page.dart';
import 'screens/recently_viewed_page.dart';
import 'screens/not_found_page.dart';
import 'screens/offline_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await initAuthListener();
    await loadShopCatalogMetadata();
    await loadProductReviews();
  } catch (e) {
    debugPrint('Firebase initialization skipped/failed: $e');
  }
  startConnectivityMonitor();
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
          darkTheme: AppTheme.darkTheme,
          theme: AppTheme.lightTheme,
          builder: (context, child) => ValueListenableBuilder<bool>(
            valueListenable: isAppOffline,
            builder: (context, offline, _) {
              if (offline) return const OfflinePage();
              return child ?? const SizedBox.shrink();
            },
          ),
          initialRoute: '/',
          onGenerateRoute: (settings) {
            final name = settings.name ?? '/';
            final uri = Uri.tryParse(name);
            if (uri != null && uri.path == '/reset-password') {
              final code = uri.queryParameters['oobCode'] ??
                  Uri.base.queryParameters['oobCode'];
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => ResetPasswordPage(oobCode: code),
              );
            }
            if (name == '/' && Uri.base.queryParameters['mode'] == 'resetPassword') {
              final code = Uri.base.queryParameters['oobCode'];
              if (code != null && code.isNotEmpty) {
                return MaterialPageRoute(
                  settings: settings,
                  builder: (_) => ResetPasswordPage(oobCode: code),
                );
              }
            }
            return null;
          },
          routes: {
            '/': (context) => const HomePage(),
            '/products': (context) => const ProductsPage(),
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
            '/reviews': (context) => const ProductReviewsPage(),
            '/about': (context) => const AboutUsPage(),
            '/policies': (context) => const PoliciesPage(),
            '/settings': (context) => const SettingsPage(),
            '/admin': (context) => const AdminShellPage(),
            '/faq': (context) => const FaqPage(),
            '/refund-status': (context) => const RefundStatusPage(),
            '/offers': (context) => const OffersPage(),
            '/payment-failure': (context) => const PaymentFailurePage(),
            '/payment-retry': (context) => const PaymentRetryPage(),
            '/shipment': (context) => const CourierShipmentPage(),
            '/recently-viewed': (context) => const RecentlyViewedPage(),
            '/offline': (context) => const OfflinePage(),
          },
          onUnknownRoute: (settings) => MaterialPageRoute(
            settings: settings,
            builder: (_) => NotFoundPage(routeName: settings.name),
          ),
        ),
      ),
    );
  }
}
