import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RatesProvider with ChangeNotifier {
  RatesProvider() {
    fetchRates();
  }

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _subscription;

  double _gold = 0;
  double _silver = 0;

  bool _isLoading = true;
  String? _errorMessage;
  DateTime? _lastUpdated;

  double get gold => _gold;
  double get silver => _silver;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime? get lastUpdated => _lastUpdated;

  bool get hasRates => _gold > 0 || _silver > 0;

  void fetchRates() {
    _subscription?.cancel();

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription = _firestore
        .collection('settings')
        .doc('rates')
        .snapshots()
        .listen(
      (doc) {
        try {
          if (!doc.exists || doc.data() == null) {
            _gold = 0;
            _silver = 0;
            _isLoading = false;
            _errorMessage = 'Live rates are not available yet.';
            notifyListeners();
            return;
          }

          final data = doc.data()!;

          _gold = _parseRate(data['gold']);
          _silver = _parseRate(data['silver']);

          final updatedAt = data['updatedAt'];
          if (updatedAt is Timestamp) {
            _lastUpdated = updatedAt.toDate();
          } else {
            _lastUpdated = DateTime.now();
          }

          _isLoading = false;
          _errorMessage = null;

          notifyListeners();
        } catch (e) {
          _isLoading = false;
          _errorMessage = 'Unable to read live rates.';
          debugPrint('Rates parsing error: $e');
          notifyListeners();
        }
      },
      onError: (error) {
        _isLoading = false;
        _errorMessage = 'Unable to load live rates.';
        debugPrint('Firestore rates stream error: $error');
        notifyListeners();
      },
    );
  }

  Future<void> refreshRates() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      final doc = await _firestore.collection('settings').doc('rates').get();

      if (!doc.exists || doc.data() == null) {
        _gold = 0;
        _silver = 0;
        _errorMessage = 'Live rates are not available yet.';
        return;
      }

      final data = doc.data()!;

      _gold = _parseRate(data['gold']);
      _silver = _parseRate(data['silver']);

      final updatedAt = data['updatedAt'];
      if (updatedAt is Timestamp) {
        _lastUpdated = updatedAt.toDate();
      } else {
        _lastUpdated = DateTime.now();
      }
    } catch (e) {
      _errorMessage = 'Unable to refresh live rates.';
      debugPrint('Refresh rates error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  double _parseRate(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toDouble();
    }

    if (value is String) {
      return double.tryParse(value.trim()) ?? 0;
    }

    return 0;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
