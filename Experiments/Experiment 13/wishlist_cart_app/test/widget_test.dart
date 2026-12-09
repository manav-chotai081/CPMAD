import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist_cart_app/models/wishlist_item.dart';
import 'package:wishlist_cart_app/state/wishlist_state.dart';
import 'package:wishlist_cart_app/main.dart';

void main() {
  test('WishlistState toggles wishlist and moves items to cart', () {
    final state = WishlistState();
    final item = WishlistItem(id: '1', name: 'Item', price: 10.0, imageUrl: '');

    state.toggleWishlist(item);
    expect(state.wishlist.length, 1);
    expect(state.isInWishlist('1'), isTrue);

    state.moveToCart(item);
    expect(state.wishlist.length, 0);
    expect(state.cart.length, 1);
    expect(state.cartTotal, 10.0);
  });

  testWidgets('WishlistCatalogScreen reflects wishlist toggle and add to cart', (WidgetTester tester) async {
    final state = WishlistState();

    await tester.pumpWidget(
      WishlistCartApp(state: state),
    );

    await tester.pumpAndSettle();

    expect(find.text('Wishlist & Cart Store'), findsOneWidget);
    expect(find.text('❤️ Wishlist Items: 0'), findsOneWidget);

    // Favorite first item
    await tester.tap(find.byKey(const Key('fav_w1')));
    await tester.pumpAndSettle();

    expect(find.text('❤️ Wishlist Items: 1'), findsOneWidget);

    // Move to cart
    await tester.tap(find.byKey(const Key('move_cart_w1')));
    await tester.pumpAndSettle();

    expect(find.text('❤️ Wishlist Items: 0'), findsOneWidget);
    expect(find.text('🛒 Cart Items: 1'), findsOneWidget);
  });
}
