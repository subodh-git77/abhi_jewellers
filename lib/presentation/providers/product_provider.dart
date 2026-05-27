import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String image;
  final double price;
  final bool isAvailable;

  Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    this.isAvailable = true,
  });

  factory Product.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return Product(
      id: doc.id,
      name: data['name']?.toString() ?? '',
      image: data['image']?.toString() ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      isAvailable: data['isAvailable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'image': image,
      'price': price,
      'isAvailable': isAvailable,
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? image,
    double? price,
    bool? isAvailable,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      price: price ?? this.price,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}

class ProductProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Product> _products = [];
  bool _isLoading = false;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;

  // 🔥 REAL-TIME PRODUCTS LISTENER
  void listenToProducts() {
    _subscription?.cancel();

    _isLoading = true;
    notifyListeners();

    _subscription = _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _products = snapshot.docs
            .map((doc) => Product.fromFirestore(doc))
            .toList();

        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        debugPrint("Products stream error: $error");
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // 🔥 SHOP SCREEN FETCH
  Future<void> fetchProducts() async {
    listenToProducts();
  }

  // 🔥 ADMIN ADD PRODUCT TO FIRESTORE
  Future<void> addProduct({
    required String name,
    required String image,
    required double price,
    bool isAvailable = true,
  }) async {
    await _firestore.collection('products').add({
      'name': name,
      'image': image,
      'price': price,
      'isAvailable': isAvailable,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // 🔥 ADMIN UPDATE STOCK STATUS IN FIRESTORE
  Future<void> updateProductAvailability(
    String productId,
    bool isAvailable,
  ) async {
    await _firestore.collection('products').doc(productId).update({
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
