import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<ProductModel>> getProducts() async {
    final snapshot = await _db.collection('products').get();

    return snapshot.docs.map((doc) {
      return ProductModel.fromFirestore(doc.data(), doc.id);
    }).toList();
  }
}
