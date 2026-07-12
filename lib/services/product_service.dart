import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/product.dart';

class ProductService extends ChangeNotifier {
  ProductService._();

  static final ProductService instance = ProductService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Product> _products = [];
  List<Product> get products => List.unmodifiable(_products);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  CollectionReference get _collection => _firestore.collection('products');

  /// Loads ALL products from Firestore (public — no ownerId filter).
  Future<void> loadProducts() async {
    try {
      _isLoading = true;
      notifyListeners();

      QuerySnapshot snapshot;
      try {
        snapshot = await _collection
            .orderBy('createdAt', descending: true)
            .get();
      } on FirebaseException catch (e) {
        if (e.code == 'failed-precondition') {
          debugPrint('Products: composite index missing. Falling back to unordered query.');
          snapshot = await _collection.get();
        } else {
          rethrow;
        }
      }

      _products = snapshot.docs
          .map((e) => Product.fromFirestore(e))
          .toList();

      _error = null;
    } on FirebaseException catch (e) {
      debugPrint('ProductService.loadProducts FirebaseException: code=${e.code}, message=${e.message}');
      _error = e.message ?? 'Gagal memuat data produk';
    } catch (e) {
      debugPrint('ProductService.loadProducts ERROR: ${e.toString()}');
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Returns only the current user's products (client-side filter).
  List<Product> getMyProducts() {
    final user = _auth.currentUser;
    if (user == null) return [];
    return _products.where((p) => p.ownerId == user.uid).toList();
  }

  Future<void> addProduct(Product product) async {
    await _collection.doc(product.id).set(product.toMap());
    await loadProducts();
  }

  Future<void> updateProduct(Product product) async {
    final user = _auth.currentUser;
    if (user == null || product.ownerId != user.uid) {
      debugPrint('ProductService.updateProduct: ownership check failed');
      return;
    }
    await _collection.doc(product.id).update(product.toMap());
    await loadProducts();
  }

  Future<void> deleteProduct(String id) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final doc = await _collection.doc(id).get();
      if (!doc.exists) return;
      final data = doc.data() as Map<String, dynamic>;
      if (data['ownerId'] != user.uid) {
        debugPrint('ProductService.deleteProduct: ownership check failed');
        return;
      }

      await _collection.doc(id).delete();
      _products.removeWhere((e) => e.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Product? getById(String id) {
    try {
      return _products.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}
