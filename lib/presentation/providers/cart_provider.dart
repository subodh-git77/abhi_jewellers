import 'package:flutter/material.dart';

class CartItem {
  final String id;
  final String name;
  final String image;
  final double price;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.quantity,
  });
}

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;

  // 🛒 ADD TO CART
  void addToCart({
    required String id,
    required String name,
    required String image,
    required double price,
  }) {
    if (_items.containsKey(id)) {
      _items[id]!.quantity++;
    } else {
      _items[id] = CartItem(
        id: id,
        name: name,
        image: image,
        price: price,
        quantity: 1,
      );
    }
    notifyListeners();
  }

  // ➕ INCREASE QUANTITY
  void increaseQuantity(String id) {
    if (_items.containsKey(id)) {
      _items[id]!.quantity++;
      notifyListeners();
    }
  }

  // ➖ DECREASE QUANTITY
  void decreaseQuantity(String id) {
    if (!_items.containsKey(id)) return;

    if (_items[id]!.quantity > 1) {
      _items[id]!.quantity--;
    } else {
      _items.remove(id);
    }

    notifyListeners();
  }

  // ❌ REMOVE ITEM
  void removeItem(String id) {
    _items.remove(id);
    notifyListeners();
  }

  // 🔢 TOTAL ITEMS COUNT
  int get itemCount {
    return _items.values.fold(0, (sum, item) => sum + item.quantity);
  }

  // 💰 TOTAL AMOUNT
  double get totalAmount {
    return _items.values.fold(
      0,
      (sum, item) => sum + (item.price * item.quantity),
    );
  }

  // 🧹 CLEAR CART
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
