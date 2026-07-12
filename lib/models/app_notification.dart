import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  final String id;
  final String ownerId;
  final String title;
  final String message;
  final String type;
  final String? targetRoute;
  final DateTime createdAt;
  bool isRead;

  AppNotification({
    required this.id,
    this.ownerId = '',
    required this.title,
    required this.message,
    required this.type,
    this.targetRoute,
    DateTime? createdAt,
    this.isRead = false,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'title': title,
      'message': message,
      'type': type,
      'targetRoute': targetRoute,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
    };
  }

  factory AppNotification.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppNotification(
      id: doc.id,
      ownerId: _toString(data['ownerId']),
      title: _toString(data['title']),
      message: _toString(data['message']),
      type: _toString(data['type']),
      targetRoute: _toStringNullable(data['targetRoute']),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] == true,
    );
  }

  static String _toString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static String? _toStringNullable(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }
}
