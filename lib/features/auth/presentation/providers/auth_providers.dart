import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/config/supabase_providers.dart';
import '../../data/repositories/supabase_auth_repository.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/request_password_reset.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/usecases/sign_out.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
);

final currentUserProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges,
);

final signInProvider = Provider<SignIn>(
  (ref) => SignIn(ref.watch(authRepositoryProvider)),
);

final signOutProvider = Provider<SignOut>(
  (ref) => SignOut(ref.watch(authRepositoryProvider)),
);

final requestPasswordResetProvider = Provider<RequestPasswordReset>(
  (ref) => RequestPasswordReset(ref.watch(authRepositoryProvider)),
);

class AuthMustChangePasswordNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  @override
  set state(bool value) => super.state = value;
}

final authMustChangePasswordProvider =
    NotifierProvider<AuthMustChangePasswordNotifier, bool>(
  AuthMustChangePasswordNotifier.new,
);

class AuthActiveUserEmailNotifier extends Notifier<String> {
  @override
  String build() => 'usuario@glow.com';

  @override
  set state(String value) => super.state = value;
}

final authActiveUserEmailProvider =
    NotifierProvider<AuthActiveUserEmailNotifier, String>(
  AuthActiveUserEmailNotifier.new,
);

class AuthUserProfile {
  final String userId;
  final String fullName;
  final String email;
  final String cpfCnpj;
  final String phone;
  final String role;
  final String? establishmentId;
  final String? employeeId;
  final bool mustChangePassword;
  final String? token;

  const AuthUserProfile({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.cpfCnpj,
    required this.phone,
    required this.role,
    this.establishmentId,
    this.employeeId,
    this.mustChangePassword = false,
    this.token,
  });

  String get roleDisplay {
    switch (role.toUpperCase()) {
      case 'SUPER_ADMIN':
        return 'SuperAdmin GLOW';
      case 'ESTABLISHMENT_OWNER':
        return 'Proprietário de Estabelecimento';
      case 'EMPLOYEE':
        return 'Profissional Parceiro';
      case 'CUSTOMER':
      default:
        return 'Cliente GLOW';
    }
  }

  factory AuthUserProfile.fromJson(Map<String, dynamic> json) {
    return AuthUserProfile(
      userId: json['userId']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      cpfCnpj: json['cpfCnpj']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? 'CUSTOMER',
      establishmentId: json['establishmentId']?.toString(),
      employeeId: json['employeeId']?.toString(),
      mustChangePassword: json['mustChangePassword'] == true,
      token: json['token']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'fullName': fullName,
    'email': email,
    'cpfCnpj': cpfCnpj,
    'phone': phone,
    'role': role,
    'establishmentId': establishmentId,
    'employeeId': employeeId,
    'mustChangePassword': mustChangePassword,
    'token': token,
  };
}

const _kAuthProfileKey = 'glow_auth_profile';

Future<AuthUserProfile?> loadPersistedAuthProfile() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kAuthProfileKey);
    if (raw == null || raw.isEmpty) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final profile = AuthUserProfile.fromJson(map);
    return profile.email.isNotEmpty ? profile : null;
  } catch (_) {
    return null;
  }
}

final initialAuthUserProfileProvider = Provider<AuthUserProfile?>((ref) => null);

class AuthActiveUserProfileNotifier extends Notifier<AuthUserProfile?> {
  @override
  AuthUserProfile? build() => ref.read(initialAuthUserProfileProvider);

  @override
  set state(AuthUserProfile? value) {
    super.state = value;
    _persist(value);
  }

  Future<void> _persist(AuthUserProfile? value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value == null) {
        await prefs.remove(_kAuthProfileKey);
      } else {
        await prefs.setString(_kAuthProfileKey, jsonEncode(value.toJson()));
      }
    } catch (_) {}
  }
}

final authActiveUserProfileProvider =
    NotifierProvider<AuthActiveUserProfileNotifier, AuthUserProfile?>(
  AuthActiveUserProfileNotifier.new,
);
