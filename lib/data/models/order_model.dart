import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final double total;
  final List<Map<String, dynamic>> items;
  final DateTime createdAt;

  // 👤 USER DETAILS
  final String? userId;
  final String? email;
  final String? name;
  final String? phone;
  final String? address;

  // 📦 STATUS
  final String status;

  OrderModel({
    required this.id,
    required this.total,
    required this.items,
    required this.createdAt,
    this.userId,
    this.email,
    this.name,
    this.phone,
    this.address,
    required this.status,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> data) {
    return OrderModel(
      id: id,

      total: (data['total'] ?? 0).toDouble(),

      // ✅ SAFE LIST
      items: List<Map<String, dynamic>>.from(data['items'] ?? []),

      // ✅ SAFE DATE
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),

      // 👤 USER DATA (FIXED)
      userId: data['userId'],
      email: data['userEmail'], // ✅ FIXED
      name: data['userName'],
      phone: data['phone'],
      address: data['address'],

      // 📦 STATUS
      status: data['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'total': total,
      'items': items,

      // ✅ FIXED TIMESTAMP
      'createdAt': Timestamp.fromDate(createdAt),

      // 👤 USER DATA
      'userId': userId,
      'userEmail': email,
      'userName': name,
      'phone': phone,
      'address': address,

      // 📦 STATUS
      'status': status,
    };
  }
}
