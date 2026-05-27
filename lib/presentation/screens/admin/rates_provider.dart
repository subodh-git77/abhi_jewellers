import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RatesProvider extends ChangeNotifier {
  double gold = 0;
  double silver = 0;

  Future<void> fetchRates() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('settings')
          .doc('rates')
          .get();

      if (doc.exists) {
        gold = (doc['gold'] ?? 0).toDouble();
        silver = (doc['silver'] ?? 0).toDouble();
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Rates fetch error: $e");
    }
  }
}
