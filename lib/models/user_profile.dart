class UserProfile {
  String name;
  String email;
  String? phone;
  String? photoUrl;

  UserProfile({
    required this.name,
    required this.email,
    this.phone,
    this.photoUrl,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'phone': phone,
        'photoUrl': photoUrl,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: _toString(json['name']),
        email: _toString(json['email']),
        phone: _toStringNullable(json['phone']),
        photoUrl: _toStringNullable(json['photoUrl']),
      );

  static String _toString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static String? _toStringNullable(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }
}
