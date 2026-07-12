import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/app_notification.dart';

class NotificationService extends ChangeNotifier {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  CollectionReference get _collection => _firestore.collection('notifications');

  Future<void> init() async {
    await loadNotifications();
  }

  Future<void> loadNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      if (user == null) {
        _notifications = [];
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Fetch personal notifications (ownerId == currentUser.uid)
      // and global notifications (ownerId == 'global') separately,
      // then merge and sort client-side to avoid composite index issues.
      final personalFuture = _collection
          .where('ownerId', isEqualTo: user.uid)
          .orderBy('createdAt', descending: true)
          .get()
          .catchError((e) {
        debugPrint('NotificationService: personal query error: $e');
        return _collection.where('ownerId', isEqualTo: user.uid).get();
      });

      final globalFuture = _collection
          .where('ownerId', isEqualTo: 'global')
          .orderBy('createdAt', descending: true)
          .get()
          .catchError((e) {
        debugPrint('NotificationService: global query error: $e');
        return _collection.where('ownerId', isEqualTo: 'global').get();
      });

      final results = await Future.wait([personalFuture, globalFuture]);

      final personalDocs = results[0].docs;
      final globalDocs = results[1].docs;

      final allDocs = [...personalDocs, ...globalDocs];
      allDocs.sort((a, b) {
        final aTime = (a.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
        final bTime = (b.data() as Map<String, dynamic>)['createdAt'] as Timestamp?;
        if (aTime == null && bTime == null) return 0;
        if (aTime == null) return 1;
        if (bTime == null) return -1;
        return bTime.compareTo(aTime);
      });

      _notifications = allDocs
          .map((e) => AppNotification.fromFirestore(e))
          .toList();
    } on FirebaseException catch (e) {
      debugPrint('NotificationService.loadNotifications FirebaseException: code=${e.code}, message=${e.message}');
      _error = 'Gagal memuat notifikasi: ${e.message}';
    } catch (e) {
      debugPrint('NotificationService.loadNotifications ERROR: ${e.toString()}');
      _error = 'Gagal memuat notifikasi: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addFromSystem(String title, String message, String type, {String? targetRoute, bool isGlobal = false}) async {
    try {
      final user = _auth.currentUser;
      final ownerId = isGlobal ? 'global' : (user?.uid ?? '');

      final docRef = await _collection.add({
        'ownerId': ownerId,
        'title': title,
        'message': message,
        'type': type,
        'targetRoute': targetRoute,
        'createdAt': Timestamp.now(),
        'isRead': false,
      });

      // Only insert into local list if it's relevant to the current user
      if (ownerId == 'global' || (user != null && ownerId == user.uid)) {
        _notifications.insert(
          0,
          AppNotification(
            id: docRef.id,
            ownerId: ownerId,
            title: title,
            message: message,
            type: type,
            targetRoute: targetRoute,
          ),
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('NotificationService.addFromSystem ERROR: ${e.toString()}');
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _collection.doc(id).update({'isRead': true});
      final idx = _notifications.indexWhere((n) => n.id == id);
      if (idx >= 0) {
        _notifications[idx].isRead = true;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('NotificationService.markAsRead ERROR: ${e.toString()}');
    }
  }
}
