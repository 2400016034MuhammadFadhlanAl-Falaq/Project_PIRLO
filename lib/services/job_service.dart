import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/job.dart';

class JobService extends ChangeNotifier {
  JobService._();
  static final JobService instance = JobService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<Job> _jobs = [];
  List<Job> get jobs => List.unmodifiable(_jobs);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  CollectionReference get _collection => _firestore.collection('jobs');

  Future<void> loadJobs() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final snapshot = await _collection.orderBy('title').get();
      _jobs = snapshot.docs.map((e) => Job.fromFirestore(e)).toList();
    } on FirebaseException catch (e) {
      debugPrint('JobService.loadJobs FirebaseException: code=${e.code}, message=${e.message}');
      _error = 'Gagal memuat data lowongan: ${e.message}';
    } catch (e) {
      debugPrint('JobService.loadJobs ERROR: ${e.toString()}');
      _error = 'Gagal memuat data lowongan: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  List<Job> search(String keyword) {
    final q = keyword.toLowerCase();
    return _jobs.where((j) =>
        j.title.toLowerCase().contains(q) ||
        j.company.toLowerCase().contains(q) ||
        j.description.toLowerCase().contains(q)).toList();
  }

  List<Job> filterByCategory(String category) {
    if (category == 'Semua') return _jobs;
    return _jobs.where((j) => j.category == category).toList();
  }

  Job? getById(String id) {
    try {
      return _jobs.firstWhere((j) => j.id == id);
    } catch (_) {
      return null;
    }
  }

  List<String> get categories => ['Semua', ..._jobs.map((j) => j.category).toSet()];
}
