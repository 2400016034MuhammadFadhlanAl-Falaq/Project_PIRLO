import 'package:cloud_firestore/cloud_firestore.dart';

class Transaction {
  final String id;
  final String ownerId;
  final String type;
  final double amount;
  final String category;
  final String date;
  final String description;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.ownerId,
    required this.type,
    required this.amount,
    required this.category,
    required this.date,
    required this.description,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'type': type,
      'amount': amount,
      'category': category,
      'date': date,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Transaction.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Transaction(
      id: doc.id,
      ownerId: _toString(data['ownerId']),
      type: _toString(data['type']),
      amount: _toDouble(data['amount']),
      category: _toString(data['category']),
      date: _toString(data['date']),
      description: _toString(data['description']),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  static String _toString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }
}
