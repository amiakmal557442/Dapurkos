class User {
  final String name;
  final String nim;
  final String email;
  final String password;
  final int age;
  final String role;

  const User({
    required this.name,
    required this.nim,
    required this.email,
    required this.password,
    required this.age,
    required this.role,
  });

  /// Creates a new [User] with updated profile fields.
  /// [nim] and [password] are intentionally immutable here.
  User copyWith({
    String? name,
    String? email,
    int? age,
    String? role,
  }) {
    return User(
      name: name ?? this.name,
      nim: nim,
      email: email ?? this.email,
      password: password,
      age: age ?? this.age,
      role: role ?? this.role,
    );
  }
}
