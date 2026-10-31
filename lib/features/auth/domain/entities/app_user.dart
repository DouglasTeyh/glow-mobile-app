enum UserRole {
  client,
  professional,
  manager;

  static UserRole fromValue(String value) {
    return switch (value) {
      'professional' => UserRole.professional,
      'manager' => UserRole.manager,
      _ => UserRole.client,
    };
  }

  String get label => switch (this) {
    UserRole.client => 'Cliente',
    UserRole.professional => 'Profissional',
    UserRole.manager => 'Gestor',
  };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.avatarUrl,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final String? avatarUrl;

  String get displayName => fullName.isEmpty ? email : fullName;

  AppUser copyWith({
    String? email,
    String? fullName,
    UserRole? role,
    String? avatarUrl,
  }) {
    return AppUser(
      id: id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
