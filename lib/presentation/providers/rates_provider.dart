import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RatesProvider with ChangeNotifier {
  double _gold = 0;
  double _silver = 0;

  double get gold => _gold;
  double get silver => _silver;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;

  void fetchRates() {
    _subscription?.cancel();

    _subscription = _firestore
        .collection('settings')
        .doc('rates')
        .snapshots()
        .listen(
      (doc) {
        try {
          if (!doc.exists) return;

          final data = doc.data();

          _gold = (data?['gold'] as num?)?.toDouble() ?? 0;
          _silver = (data?['silver'] as num?)?.toDouble() ?? 0;

          notifyListeners();
        } catch (e) {
          debugPrint("Rates parsing error: $e");
        }
      },
      onError: (error) {
        debugPrint("Firestore stream error: $error");
      },
    );
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
