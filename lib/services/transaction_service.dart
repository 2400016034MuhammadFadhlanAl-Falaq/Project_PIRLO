import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/transaction.dart';

class TransactionService extends ChangeNotifier {
  TransactionService._();
  static final TransactionService instance = TransactionService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<Transaction> _transactions = [];
  List<Transaction> get transactions => List.unmodifiable(_transactions);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  CollectionReference get _collection => _firestore.collection('transactions');

  Future<void> loadTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      if (user == null) {
        _transactions = [];
        return;
      }

      QuerySnapshot snapshot;
      try {
        snapshot = await _collection
            .where('ownerId', isEqualTo: user.uid)
            .orderBy('createdAt', descending: true)
            .get();
      } on FirebaseException catch (e) {
        if (e.code == 'failed-precondition') {
          debugPrint('=== FIRESTORE COMPOSITE INDEX REQUIRED ===');
          debugPrint('Firestore error message: ${e.message}');
          debugPrint('Create index here: https://console.firebase.google.com/project/${_firestore.app.options.projectId}/firestore/indexes');
          debugPrint('===========================================');
          snapshot = await _collection
              .where('ownerId', isEqualTo: user.uid)
              .get();
        } else {
          rethrow;
        }
      }

      _transactions = snapshot.docs
          .map((e) => Transaction.fromFirestore(e))
          .toList();

      _transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } on FirebaseException catch (e) {
      debugPrint('TransactionService.loadTransactions FirebaseException: code=${e.code}, message=${e.message}');
      if (e.code == 'failed-precondition') {
        _error = 'Indeks Firestore belum dibuat. Buka Firebase Console → Firestore → Indexes untuk membuat indeks.';
      } else if (e.code == 'permission-denied') {
        _error = 'Akses ditolak. Periksa Firestore Security Rules.';
      } else {
        _error = 'Gagal memuat data transaksi: ${e.message}';
      }
    } catch (e) {
      debugPrint('TransactionService.loadTransactions ERROR: ${e.toString()}');
      _error = 'Gagal memuat data transaksi: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(Transaction t) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User tidak terautentikasi');

    final docRef = await _collection.add({
      ...t.toMap(),
      'ownerId': user.uid,
    });

    final newTransaction = Transaction(
      id: docRef.id,
      ownerId: user.uid,
      type: t.type,
      amount: t.amount,
      category: t.category,
      date: t.date,
      description: t.description,
      createdAt: t.createdAt,
    );

    _transactions.insert(0, newTransaction);
    notifyListeners();
  }

  double get totalIncome =>
      _transactions.where((t) => t.type == 'income').fold(0, (prev, t) => prev + t.amount);

  double get totalExpense =>
      _transactions.where((t) => t.type == 'expense').fold(0, (prev, t) => prev + t.amount);

  double get netBalance => totalIncome - totalExpense;
}
