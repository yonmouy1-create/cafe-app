import 'package:flutter/foundation.dart';

import '../models/cart.dart';
import '../services/api_client.dart';
import '../services/cafe_api.dart';

class CartProvider extends ChangeNotifier {
  final CafeApi api;
  CartProvider(this.api);

  Cart cart = const Cart();
  bool loading = false;

  int get count => cart.itemsCount;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      cart = await api.cart();
    } on ApiException {
      // keep the previous cart; screens show their own errors for actions
    }
    loading = false;
    notifyListeners();
  }

  Future<void> add(int menuItemId,
      {String? size, String? milk, int quantity = 1}) async {
    cart = await api.addToCart(menuItemId,
        size: size, milk: milk, quantity: quantity);
    notifyListeners();
  }

  Future<void> setQuantity(CartLine line, int quantity) async {
    cart = await api.setCartQuantity(line.id, quantity);
    notifyListeners();
  }

  Future<void> remove(CartLine line) async {
    cart = await api.removeCartLine(line.id);
    notifyListeners();
  }

  /// After checkout the server clears the cart; mirror it locally.
  void clearLocal() {
    cart = const Cart();
    notifyListeners();
  }
}
