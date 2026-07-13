/// Who is logged in, and which home screen the app should show.
class AuthUser {
  final int id;
  final String username;
  final String role; // 'student' | 'teacher' | 'admin'
  final String name;
  final String email;

  const AuthUser({
    required this.id,
    required this.username,
    required this.role,
    required this.name,
    this.email = '',
  });

  bool get isStudent => role == 'student';
  bool get isTeacher => role == 'teacher';
  bool get isAdmin => role == 'admin';

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      username: json['username'] ?? '',
      role: json['role'] ?? 'unknown',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}
