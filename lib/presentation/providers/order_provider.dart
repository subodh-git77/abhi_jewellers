import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../data/models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String statusPending = 'pending';
  static const String statusConfirmed = 'confirmed';
  static const String statusProcessing = 'processing';
  static const String statusDelivered = 'delivered';
  static const String statusCancelled = 'cancelled';

  final List<String> allowedStatuses = const [
    statusPending,
    statusConfirmed,
    statusProcessing,
    statusDelivered,
    statusCancelled,
  ];

  List<OrderModel> _orders = [];
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSubscription;

  bool _isLoading = false;
  String? _errorMessage;

  List<OrderModel> get orders => List.unmodifiable(_orders);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasOrders => _orders.isNotEmpty;

  Future<String?> placeOrder({
    required double total,
    required List<Map<String, dynamic>> items,
    required String userId,
    required String email,
    required String address,
    required String phone,
    String? name,
  }) async {
    try {
      if (userId.trim().isEmpty) {
        return 'User not found. Please login again.';
      }

      if (items.isEmpty) {
        return 'Cart is empty.';
      }

      if (total <= 0) {
        return 'Invalid order amount.';
      }

      if (phone.trim().isEmpty) {
        return 'Phone number is required.';
      }

      if (address.trim().isEmpty) {
        return 'Address is required.';
      }

      _setLoading(true);
      _errorMessage = null;

      await _firestore.collection('orders').add({
        'total': total,
        'items': items,
        'itemCount': items.length,

        'userId': userId.trim(),
        'userEmail': email.trim(),
        'userName': name?.trim() ?? '',
        'address': address.trim(),
        'phone': phone.trim(),

        'status': statusPending,

        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _setLoading(false);
      return null;
    } catch (e) {
      debugPrint('Place order error: $e');
      _setLoading(false);
      _errorMessage = 'Order failed. Please try again.';
      return _errorMessage;
    }
  }

  void listenToOrders() {
    _ordersSubscription?.cancel();

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _ordersSubscription = _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _orders = snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
            .toList();

        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        debugPrint('Admin orders stream error: $error');
        _orders = [];
        _isLoading = false;
        _errorMessage = 'Unable to load orders.';
        notifyListeners();
      },
    );
  }

  void listenToUserOrders(String userId) {
    if (userId.trim().isEmpty) {
      _orders = [];
      _errorMessage = 'User not found.';
      notifyListeners();
      return;
    }

    _ordersSubscription?.cancel();

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _ordersSubscription = _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId.trim())
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _orders = snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
            .toList();

        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (error) {
        debugPrint('User orders stream error: $error');
        _orders = [];
        _isLoading = false;
        _errorMessage =
            'Unable to load your orders. Firestore index may be required.';
        notifyListeners();
      },
    );
  }

  Future<String?> updateOrderStatus(String orderId, String status) async {
    try {
      if (orderId.trim().isEmpty) {
        return 'Invalid order ID.';
      }

      if (!allowedStatuses.contains(status)) {
        return 'Invalid order status.';
      }

      await _firestore.collection('orders').doc(orderId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return null;
    } catch (e) {
      debugPrint('Update order status error: $e');
      return 'Status update failed.';
    }
  }

  OrderModel? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (_) {
      return null;
    }
  }

  List<OrderModel> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }

  void stopListening() {
    _ordersSubscription?.cancel();
    _ordersSubscription = null;
  }

  void clearOrders() {
    _orders = [];
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    super.dispose();
  }
}
