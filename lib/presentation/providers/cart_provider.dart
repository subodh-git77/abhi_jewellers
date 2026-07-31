import 'package:flutter/material.dart';

class CartItem {
  final String id;
  final String name;
  final String image;
  final double price;
  final int quantity;

  const CartItem({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.quantity,
  });

  double get totalPrice => price * quantity;

  CartItem copyWith({
    String? id,
    String? name,
    String? image,
    double? price,
    int? quantity,
  }) {
    return CartItem(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
    );
  }
}

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => Map.unmodifiable(_items);

  List<CartItem> get cartItems => _items.values.toList();

  bool get isEmpty => _items.isEmpty;

  bool get isNotEmpty => _items.isNotEmpty;

  int get itemCount {
    return _items.values.fold(
      0,
      (sum, item) => sum + item.quantity,
    );
  }

  double get totalAmount {
    return _items.values.fold(
      0,
      (sum, item) => sum + item.totalPrice,
    );
  }

  void addToCart({
    required String id,
    required String name,
    required String image,
    required double price,
  }) {
    if (id.trim().isEmpty || name.trim().isEmpty || price <= 0) {
      return;
    }

    if (_items.containsKey(id)) {
      final existingItem = _items[id]!;

      _items[id] = existingItem.copyWith(
        quantity: existingItem.quantity + 1,
      );
    } else {
      _items[id] = CartItem(
        id: id,
        name: name.trim(),
        image: image.trim(),
        price: price,
        quantity: 1,
      );
    }

    notifyListeners();
  }

  void increaseQuantity(String id) {
    if (!_items.containsKey(id)) return;

    final item = _items[id]!;

    _items[id] = item.copyWith(
      quantity: item.quantity + 1,
    );

    notifyListeners();
  }

  void decreaseQuantity(String id) {
    if (!_items.containsKey(id)) return;

    final item = _items[id]!;

    if (item.quantity > 1) {
      _items[id] = item.copyWith(
        quantity: item.quantity - 1,
      );
    } else {
      _items.remove(id);
    }

    notifyListeners();
  }

  void setQuantity(String id, int quantity) {
    if (!_items.containsKey(id)) return;

    if (quantity <= 0) {
      _items.remove(id);
    } else {
      final item = _items[id]!;
      _items[id] = item.copyWith(quantity: quantity);
    }

    notifyListeners();
  }

  void removeItem(String id) {
    if (!_items.containsKey(id)) return;

    _items.remove(id);
    notifyListeners();
  }

  bool containsProduct(String id) {
    return _items.containsKey(id);
  }

  int getProductQuantity(String id) {
    return _items[id]?.quantity ?? 0;
  }

  String generateOrderSummary() {
    if (_items.isEmpty) {
      return 'Cart is empty';
    }

    final buffer = StringBuffer();

    buffer.writeln('Abhi Jewellers Order Details');
    buffer.writeln('----------------------------');

    for (final item in _items.values) {
      buffer.writeln(
        '${item.name} x ${item.quantity} = ₹${item.totalPrice.toStringAsFixed(2)}',
      );
    }

    buffer.writeln('----------------------------');
    buffer.writeln('Total: ₹${totalAmount.toStringAsFixed(2)}');

    return buffer.toString();
  }

  void clearCart() {
    if (_items.isEmpty) return;

    _items.clear();
    notifyListeners();
  }
}
