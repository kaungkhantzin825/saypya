class User {
  final int id;
  final String name;
  final String email;
  final String role;
  final String status;
  final String? bio;
  final String? phone;
  final String? country;
  final String? avatarUrl;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    this.bio,
    this.phone,
    this.country,
    this.avatarUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'student',
      status: json['status'] as String? ?? 'active',
      bio: json['bio'] as String?,
      phone: json['phone'] as String?,
      country: json['country'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'status': status,
      'bio': bio,
      'phone': phone,
      'country': country,
      'avatar_url': avatarUrl,
    };
  }
}
