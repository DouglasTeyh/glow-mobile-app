enum UserRole {
  client,
  professional,
  manager,
  superAdmin;

  static UserRole fromValue(String value) {
    return switch (value) {
      'professional' => UserRole.professional,
      'manager' => UserRole.manager,
      'superAdmin' || 'admin' => UserRole.superAdmin,
      _ => UserRole.client,
    };
  }

  String get label => switch (this) {
    UserRole.client => 'Cliente',
    UserRole.professional => 'Profissional',
    UserRole.manager => 'Gestor',
    UserRole.superAdmin => 'SuperAdmin',
  };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.avatarUrl,
    this.mustChangePassword = false,
    this.corporateEmail,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final String? avatarUrl;
  final bool mustChangePassword;
  final String? corporateEmail;

  String get displayName => fullName.isEmpty ? email : fullName;

  AppUser copyWith({
    String? email,
    String? fullName,
    UserRole? role,
    String? avatarUrl,
    bool? mustChangePassword,
    String? corporateEmail,
  }) {
    return AppUser(
      id: id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      corporateEmail: corporateEmail ?? this.corporateEmail,
    );
  }
}
