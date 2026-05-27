import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<OrderModel> _orders = [];
  List<OrderModel> get orders => _orders;

  StreamSubscription? _ordersSubscription;

  // 📦 PLACE ORDER
  Future<void> placeOrder({
    required double total,
    required List<Map<String, dynamic>> items,
    required String userId,
    required String email,
    required String address,
    required String phone,
    String? name, // optional
  }) async {
    try {
      await _firestore.collection('orders').add({
        'total': total,
        'items': items,

        // 👤 USER INFO (FIXED)
        'userId': userId,
        'userEmail': email, // ✅ FIXED
        'userName': name ?? '',
        'address': address,
        'phone': phone,

        // 🚚 STATUS
        'status': 'pending',

        // ⏱ TIME
        'createdAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception("Order failed: $e");
    }
  }

  // 🔴 ADMIN - REAL TIME ORDERS
  void listenToOrders() {
    _ordersSubscription?.cancel();

    _ordersSubscription = _firestore
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      _orders = snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
          .toList();

      notifyListeners();
    });
  }

  // 👤 USER - REAL TIME ORDERS
  void listenToUserOrders(String userId) {
    _ordersSubscription?.cancel();

    _ordersSubscription = _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
      (snapshot) {
        _orders = snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
            .toList();

        notifyListeners();
      },
      onError: (error) {
        debugPrint("Firestore Index Error: $error");
      },
    );
  }

  // 🔄 UPDATE STATUS (ADMIN)
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _firestore
          .collection('orders')
          .doc(orderId)
          .update({'status': status});
    } catch (e) {
      throw Exception("Status update failed: $e");
    }
  }

  // 🧹 CLEANUP
  @override
  void dispose() {
    _ordersSubscription?.cancel();
    super.dispose();
  }
}
