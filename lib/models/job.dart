import 'package:cloud_firestore/cloud_firestore.dart';

class Job {
  final String id;
  final String title;
  final String company;
  final String location;
  final String category;
  final String salary;
  final String description;
  final String contact;

  const Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.category,
    required this.salary,
    required this.description,
    required this.contact,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'company': company,
      'location': location,
      'category': category,
      'salary': salary,
      'description': description,
      'contact': contact,
    };
  }

  factory Job.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Job(
      id: doc.id,
      title: _toString(data['title']),
      company: _toString(data['company']),
      location: _toString(data['location']),
      category: _toString(data['category']),
      salary: _toString(data['salary']),
      description: _toString(data['description']),
      contact: _toString(data['contact']),
    );
  }

  static String _toString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }
}
