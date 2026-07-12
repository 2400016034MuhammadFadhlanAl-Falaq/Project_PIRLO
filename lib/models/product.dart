import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final String category;
  final int price;
  final int stock;
  final String imageUrl;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.stock,
    required this.imageUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'category': category,
      'price': price,
      'stock': stock,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Product.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Product(
      id: doc.id,
      ownerId: _toString(data['ownerId']),
      name: _toString(data['name']),
      description: _toString(data['description']),
      category: _toString(data['category']),
      price: _toInt(data['price']),
      stock: _toInt(data['stock']),
      imageUrl: _toString(data['imageUrl']),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  static String _toString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}
