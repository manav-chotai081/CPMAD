import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_cart_app/models/product_model.dart';
import 'package:shopping_cart_app/state/cart_state.dart';
import 'package:shopping_cart_app/services/product_api_service.dart';
import 'package:shopping_cart_app/screens/product_catalog_screen.dart';

class FakeTestApiService extends ProductApiService {
  @override
  Future<List<Product>> fetchProducts() async {
    return [
      Product(
        id: 1,
        title: 'Wireless Headphones',
        price: 50.0,
        category: 'Electronics',
        description: 'Test headphones',
      ),
      Product(
        id: 2,
        title: 'Running Shoes',
        price: 75.0,
        category: 'Clothing',
        description: 'Test shoes',
      ),
    ];
  }
}

void main() {
  test('CartState calculates quantity and subtotal properly', () {
    final state = CartState();
    final p1 = Product(id: 1, title: 'Item 1', price: 20.0, category: 'General', description: 'Desc');
    final p2 = Product(id: 2, title: 'Item 2', price: 30.0, category: 'General', description: 'Desc');

    state.addToCart(p1);
    state.addToCart(p1); // quantity 2
    state.addToCart(p2); // quantity 1

    expect(state.totalItemCount, 3);
    expect(state.totalAmount, 70.0); // 20*2 + 30*1

    state.removeFromCart(p1);
    expect(state.totalItemCount, 2);
    expect(state.totalAmount, 50.0);
  });

  testWidgets('ProductCatalogScreen displays products, adds to cart, and updates badge',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cartState = CartState();
    final fakeService = FakeTestApiService();

    await tester.pumpWidget(
      MaterialApp(
        home: ProductCatalogScreen(
          apiService: fakeService,
          cartState: cartState,
        ),
      ),
    );

    // Initial loading indicator
    expect(find.byKey(const Key('loading_indicator')), findsOneWidget);

    await tester.pumpAndSettle();

    // Verify products list
    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.text('Running Shoes'), findsOneWidget);

    // Tap Add to Cart for Headphones
    await tester.tap(find.byKey(const Key('add_to_cart_1')));
    await tester.pumpAndSettle();

    // Open Cart Screen
    await tester.tap(find.byKey(const Key('open_cart_btn')));
    await tester.pumpAndSettle();

    // In CartScreen
    expect(find.text('My Shopping Cart'), findsOneWidget);
    expect(find.text('Total: \$50.00'), findsOneWidget);
  });
}
