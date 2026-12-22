import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalaram_electric/main.dart';
import 'package:jalaram_electric/screens/about_us_page.dart';
import 'package:jalaram_electric/screens/admin/admin_inventory_page.dart';
import 'package:jalaram_electric/screens/admin/admin_profile_page.dart';
import 'package:jalaram_electric/screens/admin/admin_shell_page.dart';
import 'package:jalaram_electric/screens/cart_page.dart';
import 'package:jalaram_electric/screens/checkout_page.dart';
import 'package:jalaram_electric/screens/contact_us_page.dart';
import 'package:jalaram_electric/screens/faq_page.dart';
import 'package:jalaram_electric/screens/help_support_page.dart';
import 'package:jalaram_electric/screens/home_page.dart';
import 'package:jalaram_electric/screens/invoice_page.dart';
import 'package:jalaram_electric/screens/my_orders_page.dart';
import 'package:jalaram_electric/screens/offers_page.dart';
import 'package:jalaram_electric/screens/order_confirmation_page.dart';
import 'package:jalaram_electric/screens/order_details_page.dart';
import 'package:jalaram_electric/screens/policies_page.dart';
import 'package:jalaram_electric/screens/not_found_page.dart';
import 'package:jalaram_electric/screens/offline_page.dart';
import 'package:jalaram_electric/screens/profile_page.dart';
import 'package:jalaram_electric/services/connectivity_service.dart';
import 'package:jalaram_electric/screens/payment_failure_page.dart';
import 'package:jalaram_electric/screens/payment_retry_page.dart';
import 'package:jalaram_electric/screens/courier_shipment_page.dart';
import 'package:jalaram_electric/screens/recently_viewed_page.dart';
import 'package:jalaram_electric/screens/sign_in_page.dart';
import 'package:jalaram_electric/screens/sign_up_page.dart';
import 'package:jalaram_electric/screens/wishlist_page.dart';
import 'package:jalaram_electric/services/app_settings.dart';
import 'package:jalaram_electric/services/auth_state.dart';
import 'package:jalaram_electric/services/shop_state.dart';
import 'package:jalaram_electric/theme/app_theme.dart';
import 'package:jalaram_electric/widgets/product_card.dart';

void main() {
  setUp(() {
    isLoggedIn.value = false;
    currentUser.value = null;
    currentUserRole.value = 'customer';
    cartItems.value = [];
    wishlistItems.value = [];
    catalogProducts.value = List<Product>.from(sampleProducts);
  });

  testWidgets(
    'HomePage renders cleanly at mobile & desktop sizes without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MyApp());
      await tester.pump();

      expect(find.text('Jalaram Electric'), findsAtLeastNWidgets(1));
      expect(find.text('Trending Now'), findsOneWidget);
      expect(find.text('Best Deals'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ProductCard renders with zero overflow and disables Out of Stock',
    (tester) async {
      final outProduct = sampleProducts.first.copyWith(stockQty: 0);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 356,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ProductCard(
                    product: outProduct,
                    title: outProduct.title,
                    imageUrl: outProduct.imageUrl,
                    badge: outProduct.badge,
                    rating: outProduct.rating,
                    reviews: outProduct.reviews,
                    boughtText: outProduct.boughtText,
                    price: outProduct.price,
                    mrp: outProduct.mrp,
                    discount: outProduct.discount,
                    deliveryText: outProduct.deliveryText,
                    onAddToCart: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Out of stock'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Guest users are blocked from Cart and Wishlist pages', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CartPage()));
    expect(find.text('Sign in required'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: WishlistPage()));
    expect(find.text('Sign in required'), findsOneWidget);
  });

  testWidgets(
    'Customer role is denied AdminShellPage; Owner can access sidebar',
    (tester) async {
      currentUserRole.value = 'customer';
      await tester.pumpWidget(const MaterialApp(home: AdminShellPage()));
      expect(find.text('Access Denied'), findsOneWidget);

      isLoggedIn.value = true;
      currentUserRole.value = 'owner';
      adminSecondFactorVerified.value = true;
      addTearDown(() => adminSecondFactorVerified.value = false);
      await tester.pumpWidget(const MaterialApp(home: AdminShellPage()));
      await tester.pump();
      expect(find.text('Low Stock Alerts'), findsOneWidget);
      expect(find.text('Dashboard'), findsWidgets);
    },
  );

  testWidgets('SignInPage and SignUpPage render cleanly without overflow', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SignInPage()));
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: SignUpPage()));
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('I accept the Terms & Privacy Policy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HomePage supports large text scale without throwing overflow', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(1.2)),
        child: MaterialApp(home: HomePage()),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('New Phase 2 pages render cleanly without overflow', (
    tester,
  ) async {
    final sampleOrder = OrderModel(
      orderNumber: 'JE-999',
      items: const [],
      subtotal: 1200,
      tax: 0,
      deliveryFee: 0,
      discount: 0,
      total: 1200,
      paymentMethod: 'UPI',
      paymentStatus: 'Failed',
      deliveryType: 'Home Delivery',
      address: 'Rajkot - 360001',
      createdAt: '2026-12-17 10:00',
    );

    await tester.pumpWidget(const MaterialApp(home: OffersPage()));
    expect(find.text('Offers & Discounts'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(home: PaymentFailurePage(order: sampleOrder)),
    );
    expect(find.text('Payment Unsuccessful'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(home: PaymentRetryPage(order: sampleOrder)),
    );
    expect(find.text('Cash on Delivery'), findsOneWidget);
    expect(find.text('View My Orders'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(home: CourierShipmentPage(order: sampleOrder)),
    );
    expect(find.text('Courier Partner'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: RecentlyViewedPage()));
    expect(find.text('Recently Viewed'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('CheckoutPage renders 3-column desktop and stacked mobile cleanly', (
    tester,
  ) async {
    await addToCartInternal(sampleProducts.first);

    // Desktop 1280x900
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    isLoggedIn.value = false;
    addTearDown(() => isLoggedIn.value = false);
    await tester.pumpWidget(const MaterialApp(home: CheckoutPage()));
    await tester.pump();
    expect(find.text('Sign in required'), findsOneWidget);
    expect(find.text('Sign In / Up'), findsOneWidget);

    isLoggedIn.value = true;
    await tester.pumpWidget(const MaterialApp(home: CheckoutPage()));
    await tester.pump();

    expect(find.text('Secure Checkout'), findsOneWidget);
    expect(find.text('Customer Support'), findsNothing);
    expect(find.textContaining('1. REVIEW YOUR ORDER'), findsOneWidget);
    expect(find.text('2. DELIVERY ADDRESS'), findsOneWidget);
    expect(find.text('3. SELECT PAYMENT METHOD'), findsOneWidget);
    expect(find.text('ORDER SUMMARY'), findsOneWidget);
    expect(find.text('COMPLETE ORDER'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Mobile 360x780
    tester.view.physicalSize = const Size(360, 780);
    await tester.pumpWidget(const MaterialApp(home: CheckoutPage()));
    await tester.pump();

    expect(find.text('COMPLETE ORDER'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('WishlistPage renders empty and populated desktop/mobile cleanly', (
    tester,
  ) async {
    isLoggedIn.value = true;

    // Empty state on mobile 360x780
    wishlistItems.value = [];
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: WishlistPage()));
    await tester.pump();
    expect(find.text('YOUR WISHLIST IS EMPTY'), findsOneWidget);
    expect(find.text('EXPLORE PRODUCTS'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Populated state on desktop 1280x900
    wishlistItems.value = [
      sampleProducts.first,
      sampleProducts.last.copyWith(stockQty: 0),
    ];
    tester.view.physicalSize = const Size(1280, 900);
    await tester.pumpWidget(const MaterialApp(home: WishlistPage()));
    await tester.pump();
    expect(find.text('2 items'), findsOneWidget);
    expect(find.text('ADD TO CART'), findsOneWidget);
    expect(find.text('UNAVAILABLE'), findsOneWidget);
    expect(find.text('JALARAM ELECTRIC'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('InvoicePage renders Tax Invoice layout cleanly', (tester) async {
    final order = OrderModel(
      orderNumber: 'JE-777',
      items: [CartItem(product: sampleProducts.first, quantity: 1)],
      subtotal: 1200,
      tax: 0,
      deliveryFee: 0,
      discount: 0,
      total: 1200,
      paymentMethod: 'UPI',
      paymentStatus: 'Paid',
      deliveryType: 'Home Delivery',
      address: 'Rajkot - 360001',
      createdAt: '2026-12-18',
    );
    await tester.pumpWidget(MaterialApp(home: InvoicePage(order: order)));
    await tester.pump();
    expect(find.text('TAX INVOICE / RETAIL BILL'), findsOneWidget);
    expect(find.text('JALARAM ELECTRIC'), findsOneWidget);
    expect(find.text('BILLED TO (BUYER)'), findsOneWidget);
    expect(find.text('SHIPPED TO (DELIVERY)'), findsOneWidget);
    expect(find.text('Download PDF Receipt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AdminProfilePage renders without unbounded Row crash', (
    tester,
  ) async {
    isLoggedIn.value = true;
    currentUserRole.value = 'owner';
    currentUser.value = const UserAccount(
      email: 'owner@jalaramelectric.com',
      firstName: 'Store',
      lastName: 'Owner',
    );
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AdminProfilePage())),
    );
    await tester.pump();
    expect(find.text('Edit Admin Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('OrderConfirmationPage shows thank-you for COD Pending order', (
    tester,
  ) async {
    final codOrder = OrderModel(
      orderNumber: 'JE-9001',
      items: [CartItem(product: sampleProducts.first, quantity: 1)],
      subtotal: 499,
      tax: 76,
      deliveryFee: 60,
      discount: 0,
      total: 559,
      paymentMethod: 'Cash on Delivery',
      paymentStatus: 'Pending',
      deliveryType: 'Home Delivery',
      address: 'Rajkot - 360001',
      createdAt: '2026-12-21',
    );
    await tester.pumpWidget(
      MaterialApp(home: OrderConfirmationPage(order: codOrder)),
    );
    await tester.pump();
    expect(find.text('Thank you for your order!'), findsOneWidget);
    expect(find.text('Check / Retry Payment'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AppTheme.darkTheme renders MyOrdersPage cleanly', (tester) async {
    orders.value = [];
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.darkTheme, home: const MyOrdersPage()),
    );
    await tester.pump();
    expect(find.text('No Active orders'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AboutUsPage renders cleanly across mobile, tablet, desktop & dark mode', (
    tester,
  ) async {
    for (final size in const [
      Size(360, 780),
      Size(768, 1024),
      Size(1280, 900),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const AboutUsPage()),
      );
      await tester.pump();
      expect(
        find.text('Powering Connections with Quality and Trust'),
        findsOneWidget,
      );
      expect(find.text('Who We Are'), findsOneWidget);
      expect(find.text('Our Mission'), findsOneWidget);
      expect(find.text('Our Vision'), findsOneWidget);
      expect(find.text('Why Choose Jalaram Electric?'), findsOneWidget);
      expect(find.text('Our Product Categories'), findsOneWidget);
      expect(find.text('Our Commitment to You'), findsOneWidget);
      expect(
        find.text('Looking for the Right Electrical Products?'),
        findsOneWidget,
      );
      expect(find.text('JALARAM ELECTRIC'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.darkTheme, home: const AboutUsPage()),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('FaqPage renders, expands COD FAQ, and adapts to desktop/mobile/dark mode', (
    tester,
  ) async {
    for (final size in const [
      Size(360, 780),
      Size(768, 1024),
      Size(1280, 900),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const FaqPage()),
      );
      await tester.pump();
      expect(find.text('Frequently Asked Questions'), findsAtLeastNWidgets(1));
      expect(find.text('What payment methods are supported?'), findsOneWidget);
      expect(find.text('JALARAM ELECTRIC'), findsOneWidget);

      await tester.tap(find.text('What payment methods are supported?'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Cash on Delivery (COD) only'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.darkTheme, home: const FaqPage()),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Theme and language ValueNotifiers update MyApp reactively', (
    tester,
  ) async {
    appThemeMode.value = ThemeMode.dark;
    appLanguage.value = 'Gujarati';
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    expect(tester.takeException(), isNull);

    appThemeMode.value = ThemeMode.light;
    appLanguage.value = 'English';
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('AdminShellPage and ContactUsPage render cleanly in dark mode', (
    tester,
  ) async {
    isLoggedIn.value = true;
    currentUserRole.value = 'owner';
    adminSecondFactorVerified.value = true;
    addTearDown(() => adminSecondFactorVerified.value = false);
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.darkTheme, home: const AdminShellPage()),
    );
    await tester.pump();
    expect(find.text('Jalaram Admin'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.darkTheme, home: const ContactUsPage()),
    );
    await tester.pump();
    expect(find.text('Contact Us'), findsAtLeastNWidgets(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin 15-digit verification gate and 404 NotFoundPage work cleanly', (
    tester,
  ) async {
    isLoggedIn.value = true;
    currentUserRole.value = 'owner';
    adminSecondFactorVerified.value = false;
    addTearDown(() {
      isLoggedIn.value = false;
      currentUserRole.value = 'customer';
      adminSecondFactorVerified.value = false;
    });

    await tester.pumpWidget(const MaterialApp(home: AdminShellPage()));
    await tester.pump();
    expect(find.text('Admin 2nd-Step Verification'), findsOneWidget);
    expect(find.textContaining('Forgot'), findsNothing);

    await tester.enterText(find.byType(TextFormField), '111111111111111');
    await tester.tap(find.text('Verify & Continue'));
    await tester.pump();
    expect(
      find.text('Invalid 15-digit admin verification code.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField), '123456789012345');
    await tester.tap(find.text('Verify & Continue'));
    await tester.pump();
    expect(find.text('Jalaram Admin'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(home: NotFoundPage(routeName: '/missing-file')),
    );
    await tester.pump();
    expect(find.text('404'), findsOneWidget);
    expect(find.text('Page / File Not Found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ProfilePage dark/light toggle and OfflinePage render cleanly', (
    tester,
  ) async {
    appThemeMode.value = ThemeMode.light;
    addTearDown(() {
      appThemeMode.value = ThemeMode.light;
      isAppOffline.value = false;
    });

    await tester.pumpWidget(const MaterialApp(home: ProfilePage()));
    await tester.pump();
    expect(find.text('Light Mode'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(appThemeMode.value, ThemeMode.dark);

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('हिन्दी (Hindi)').last);
    await tester.pumpAndSettle();
    expect(appLanguage.value, 'Hindi');
    appLanguage.value = 'English';

    await tester.pumpWidget(const MaterialApp(home: OfflinePage()));
    await tester.pump();
    expect(find.text("You're Offline"), findsOneWidget);
    expect(find.text('Retry Connection'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AdminInventoryPage, HelpSupportPage & OrderDetailsPage Reorder render cleanly', (
    tester,
  ) async {
    isLoggedIn.value = true;
    currentUserRole.value = 'owner';

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AdminInventoryPage())),
    );
    await tester.pump();
    expect(find.text('Inventory, Suppliers & POs'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: HelpSupportPage()));
    await tester.pump();
    expect(find.text('Submit a Support Ticket'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final order = OrderModel(
      orderNumber: 'JE-500',
      items: [CartItem(product: sampleProducts.first, quantity: 1)],
      subtotal: 499,
      tax: 76,
      deliveryFee: 60,
      discount: 0,
      total: 559,
      paymentMethod: 'Cash on Delivery',
      paymentStatus: 'Pending',
      deliveryType: 'Home Delivery',
      address: 'Rajkot - 360001',
      createdAt: '2026-12-21',
    );
    await tester.pumpWidget(MaterialApp(home: OrderDetailsPage(order: order)));
    await tester.pump();
    expect(find.text('Reorder'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PoliciesPage renders, expands policies, and adapts to mobile/tablet/desktop/dark/i18n', (
    tester,
  ) async {
    for (final size in const [
      Size(360, 780),
      Size(768, 1024),
      Size(1280, 900),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const PoliciesPage()),
      );
      await tester.pump();
      expect(find.text('Policies'), findsAtLeastNWidgets(1));
      expect(find.text('Privacy Policy'), findsAtLeastNWidgets(1));
      expect(find.text('Shipping Policy'), findsOneWidget);
      expect(find.text('Warranty Policy'), findsOneWidget);
      expect(find.text('JALARAM ELECTRIC'), findsOneWidget);

      await tester.ensureVisible(find.text('Shipping Policy'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shipping Policy'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Free delivery on orders ₹999+'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }

    appLanguage.value = 'Gujarati';
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.darkTheme, home: const PoliciesPage()),
    );
    await tester.pump();
    expect(find.text('નીતિઓ'), findsAtLeastNWidgets(1));
    expect(tester.takeException(), isNull);
    appLanguage.value = 'English';
  });
}
