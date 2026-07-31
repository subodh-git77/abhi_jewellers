import 'package:cloud_firestore/cloud_firestore.dart';

class OrderModel {
  final String id;
  final double total;
  final List<Map<String, dynamic>> items;
  final DateTime createdAt;
  final DateTime? updatedAt;

  final String userId;
  final String email;
  final String name;
  final String phone;
  final String address;

  final String status;

  const OrderModel({
    required this.id,
    required this.total,
    required this.items,
    required this.createdAt,
    this.updatedAt,
    required this.userId,
    required this.email,
    required this.name,
    required this.phone,
    required this.address,
    required this.status,
  });

  factory OrderModel.fromMap(String id, Map<String, dynamic> data) {
    return OrderModel(
      id: id,
      total: _parseDouble(data['total']),
      items: _parseItems(data['items']),
      createdAt: _parseDateTime(data['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDateTime(data['updatedAt']),
      userId: data['userId']?.toString() ?? '',
      email: data['userEmail']?.toString() ?? '',
      name: data['userName']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      address: data['address']?.toString() ?? '',
      status: data['status']?.toString() ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'total': total,
      'items': items,
      'userId': userId,
      'userEmail': email,
      'userName': name,
      'phone': phone,
      'address': address,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  OrderModel copyWith({
    String? id,
    double? total,
    List<Map<String, dynamic>>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? userId,
    String? email,
    String? name,
    String? phone,
    String? address,
    String? status,
  }) {
    return OrderModel(
      id: id ?? this.id,
      total: total ?? this.total,
      items: items ?? this.items,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userId: userId ?? this.userId,
      email: email ?? this.email,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      status: status ?? this.status,
    );
  }

  int get itemCount => items.fold<int>(
        0,
        (sum, item) => sum + _parseInt(item['quantity']),
      );

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isProcessing => status == 'processing';
  bool get isDelivered => status == 'delivered';
  bool get isCancelled => status == 'cancelled';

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

  static int _parseInt(dynamic value) {
    if (value == null) return 0;

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    if (value is String) {
      return int.tryParse(value.trim()) ?? 0;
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

  static List<Map<String, dynamic>> _parseItems(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }
}
