class AuthAccount {
  const AuthAccount({
    required this.name,
    required this.email,
    required this.password,
  });

  final String name;
  final String email;
  final String password;

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
    };
  }

  factory AuthAccount.fromJson(Map<String, dynamic> json) {
    return AuthAccount(
      name: json['name'] as String? ?? 'Student',
      email: json['email'] as String? ?? '',
      password: json['password'] as String? ?? '',
    );
  }
}

class AuthResult {
  const AuthResult._({
    required this.success,
    this.errorMessage,
  });

  const AuthResult.ok() : this._(success: true);

  const AuthResult.error(String message)
    : this._(success: false, errorMessage: message);

  final bool success;
  final String? errorMessage;
}
