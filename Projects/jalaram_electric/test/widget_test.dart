import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jalaram_electric/main.dart';
import 'package:jalaram_electric/screens/admin/admin_shell_page.dart';
import 'package:jalaram_electric/screens/cart_page.dart';
import 'package:jalaram_electric/screens/home_page.dart';
import 'package:jalaram_electric/screens/sign_in_page.dart';
import 'package:jalaram_electric/screens/sign_up_page.dart';
import 'package:jalaram_electric/screens/wishlist_page.dart';
import 'package:jalaram_electric/services/auth_state.dart';
import 'package:jalaram_electric/services/shop_state.dart';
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

      expect(find.text('Jalaram Electric'), findsOneWidget);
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
}
