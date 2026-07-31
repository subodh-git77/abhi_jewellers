import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String image;
  final double price;
  final bool isAvailable;

  final String category;
  final String purity;
  final String description;
  final double weight;
  final double makingCharges;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    this.isAvailable = true,
    this.category = 'General',
    this.purity = '',
    this.description = '',
    this.weight = 0,
    this.makingCharges = 0,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    return Product(
      id: doc.id,
      name: data['name']?.toString() ?? '',
      image: data['image']?.toString() ?? '',
      price: _parseDouble(data['price']),
      isAvailable: data['isAvailable'] as bool? ?? true,
      category: data['category']?.toString() ?? 'General',
      purity: data['purity']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      weight: _parseDouble(data['weight']),
      makingCharges: _parseDouble(data['makingCharges']),
      createdAt: _parseDateTime(data['createdAt']),
      updatedAt: _parseDateTime(data['updatedAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name.trim(),
      'image': image.trim(),
      'price': price,
      'isAvailable': isAvailable,
      'category': category.trim(),
      'purity': purity.trim(),
      'description': description.trim(),
      'weight': weight,
      'makingCharges': makingCharges,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Product copyWith({
    String? id,
    String? name,
    String? image,
    double? price,
    bool? isAvailable,
    String? category,
    String? purity,
    String? description,
    double? weight,
    double? makingCharges,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      image: image ?? this.image,
      price: price ?? this.price,
      isAvailable: isAvailable ?? this.isAvailable,
      category: category ?? this.category,
      purity: purity ?? this.purity,
      description: description ?? this.description,
      weight: weight ?? this.weight,
      makingCharges: makingCharges ?? this.makingCharges,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value.trim()) ?? 0;
    }

    return 0;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    return null;
  }
}

class ProductProvider with ChangeNotifier {
  ProductProvider() {
    listenToProducts();
  }

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  List<Product> _products = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Product> get products => List.unmodifiable(_products);

  List<Product> get availableProducts =>
      _products.where((product) => product.isAvailable).toList();

  List<Product> get outOfStockProducts =>
      _products.where((product) => !product.isAvailable).toList();

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool get hasProducts => _products.isNotEmpty;

  void listenToProducts() {
    _subscription?.cancel();

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription = _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _products = snapshot.docs
            .map((doc) => Product.fromFirestore(doc))
            .where((product) => product.name.trim().isNotEmpty)
            .toList();

        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        debugPrint('Products stream error: $error');
        _isLoading = false;
        _errorMessage = 'Unable to load products.';
        notifyListeners();
      },
    );
  }

  Future<void> fetchProducts() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final snapshot = await _firestore
          .collection('products')
          .orderBy('createdAt', descending: true)
          .get();

      _products = snapshot.docs
          .map((doc) => Product.fromFirestore(doc))
          .where((product) => product.name.trim().isNotEmpty)
          .toList();

      _errorMessage = null;
    } catch (e) {
      debugPrint('Fetch products error: $e');
      _errorMessage = 'Unable to fetch products.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Product> searchProducts(String query) {
    final keyword = query.trim().toLowerCase();

    if (keyword.isEmpty) {
      return availableProducts;
    }

    return _products.where((product) {
      return product.name.toLowerCase().contains(keyword) ||
          product.category.toLowerCase().contains(keyword) ||
          product.purity.toLowerCase().contains(keyword);
    }).toList();
  }

  List<Product> filterByCategory(String category) {
    final selectedCategory = category.trim().toLowerCase();

    if (selectedCategory.isEmpty || selectedCategory == 'all') {
      return availableProducts;
    }

    return availableProducts.where((product) {
      return product.category.toLowerCase() == selectedCategory;
    }).toList();
  }

  Product? getProductById(String productId) {
    try {
      return _products.firstWhere((product) => product.id == productId);
    } catch (_) {
      return null;
    }
  }

  Future<String?> addProduct({
    required String name,
    required String image,
    required double price,
    bool isAvailable = true,
    String category = 'General',
    String purity = '',
    String description = '',
    double weight = 0,
    double makingCharges = 0,
  }) async {
    try {
      if (name.trim().isEmpty) {
        return 'Product name is required.';
      }

      if (price <= 0) {
        return 'Product price must be greater than 0.';
      }

      await _firestore.collection('products').add({
        'name': name.trim(),
        'image': image.trim(),
        'price': price,
        'isAvailable': isAvailable,
        'category': category.trim().isEmpty ? 'General' : category.trim(),
        'purity': purity.trim(),
        'description': description.trim(),
        'weight': weight,
        'makingCharges': makingCharges,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return null;
    } catch (e) {
      debugPrint('Add product error: $e');
      return 'Unable to add product.';
    }
  }

  Future<String?> updateProduct(Product product) async {
    try {
      if (product.id.trim().isEmpty) {
        return 'Invalid product ID.';
      }

      if (product.name.trim().isEmpty) {
        return 'Product name is required.';
      }

      if (product.price <= 0) {
        return 'Product price must be greater than 0.';
      }

      await _firestore
          .collection('products')
          .doc(product.id)
          .update(product.toFirestore());

      return null;
    } catch (e) {
      debugPrint('Update product error: $e');
      return 'Unable to update product.';
    }
  }

  Future<String?> updateProductAvailability(
    String productId,
    bool isAvailable,
  ) async {
    try {
      if (productId.trim().isEmpty) {
        return 'Invalid product ID.';
      }

      await _firestore.collection('products').doc(productId).update({
        'isAvailable': isAvailable,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return null;
    } catch (e) {
      debugPrint('Update product availability error: $e');
      return 'Unable to update product status.';
    }
  }

  Future<String?> deleteProduct(String productId) async {
    try {
      if (productId.trim().isEmpty) {
        return 'Invalid product ID.';
      }

      await _firestore.collection('products').doc(productId).delete();

      return null;
    } catch (e) {
      debugPrint('Delete product error: $e');
      return 'Unable to delete product.';
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
