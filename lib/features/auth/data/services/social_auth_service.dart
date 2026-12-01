import 'dart:convert';
import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/env.dart';
import '../../presentation/providers/auth_providers.dart';

class SocialAuthService {
  bool _initialized = false;

  static String get baseUrl => Env.apiBaseUrl;

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      try {
        await GoogleSignIn.instance.initialize();
      } catch (_) {}
      _initialized = true;
    }
  }

  Future<AuthUserProfile?> signInWithGoogle() async {
    try {
      await _ensureInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final email = account.email.trim().toLowerCase();
      final name = account.displayName ?? 'Usuário Google';
      final id = account.id;

      return await _callSocialLoginBackend(
        provider: 'GOOGLE',
        email: email,
        fullName: name,
        providerId: id,
      );
    } catch (_) {
      return null;
    }
  }

  Future<AuthUserProfile?> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final email = credential.email ?? 'apple_${credential.userIdentifier?.substring(0, 8) ?? "user"}@glow.app';
      final givenName = credential.givenName ?? '';
      final familyName = credential.familyName ?? '';
      final fullName = ('$givenName $familyName').trim().isNotEmpty
          ? ('$givenName $familyName').trim()
          : 'Usuário Apple';

      return await _callSocialLoginBackend(
        provider: 'APPLE',
        email: email,
        fullName: fullName,
        providerId: credential.userIdentifier ?? '',
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveProfileCache({
    required AuthUserProfile profile,
    String? birthDate,
  }) async {
    final email = profile.email.trim().toLowerCase();
    if (email.isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'glow_profile_cache_$email',
        jsonEncode({
          'userId': profile.userId,
          'fullName': profile.fullName,
          'email': email,
          'cpfCnpj': profile.cpfCnpj,
          'phone': profile.phone,
          if (birthDate != null && birthDate.isNotEmpty) 'birthDate': birthDate,
          'role': profile.role,
        }),
      );
    } catch (_) {}

    if (Env.hasSupabaseConfig) {
      try {
        await Supabase.instance.client.from('glow_user_profiles').upsert({
          'email': email,
          'user_id': profile.userId,
          'full_name': profile.fullName,
          'cpf_cnpj': profile.cpfCnpj,
          'phone': profile.phone,
          if (birthDate != null && birthDate.isNotEmpty) 'birth_date': birthDate,
          'role': profile.role,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (_) {}
    }
  }

  static Future<Map<String, String>?> loadProfileCache(String email) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    if (Env.hasSupabaseConfig) {
      try {
        final row = await Supabase.instance.client
            .from('glow_user_profiles')
            .select()
            .eq('email', normalized)
            .maybeSingle();
        if (row != null) {
          final cpf = row['cpf_cnpj']?.toString() ?? '';
          final phone = row['phone']?.toString() ?? '';
          if (cpf.isNotEmpty && phone.isNotEmpty) {
            return {
              'fullName': row['full_name']?.toString() ?? '',
              'cpfCnpj': cpf,
              'phone': phone,
              'birthDate': row['birth_date']?.toString() ?? '',
            };
          }
        }
      } catch (_) {}
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('glow_profile_cache_$normalized');
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final cpf = map['cpfCnpj']?.toString() ?? '';
        final phone = map['phone']?.toString() ?? '';
        if (cpf.isNotEmpty && phone.isNotEmpty) {
          return {
            'fullName': map['fullName']?.toString() ?? '',
            'cpfCnpj': cpf,
            'phone': phone,
            'birthDate': map['birthDate']?.toString() ?? '',
          };
        }
      }
    } catch (_) {}

    return null;
  }

  Future<AuthUserProfile> _callSocialLoginBackend({
    required String provider,
    required String email,
    required String fullName,
    required String providerId,
  }) async {
    AuthUserProfile? backendProfile;
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      final req = await client.postUrl(Uri.parse('$baseUrl/api/v1/auth/social-login'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({
        'provider': provider,
        'email': email,
        'fullName': fullName,
        'providerId': providerId,
      }));
      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();
      client.close();

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(body) as Map<String, dynamic>;
        backendProfile = AuthUserProfile.fromJson(data);
      }
    } catch (_) {}

    if (backendProfile != null &&
        backendProfile.cpfCnpj.isNotEmpty &&
        backendProfile.phone.isNotEmpty) {
      await saveProfileCache(profile: backendProfile);
      return backendProfile;
    }

    final cached = await loadProfileCache(email);
    final base = backendProfile ??
        AuthUserProfile(
          userId: 'usr_${provider.toLowerCase()}_${DateTime.now().millisecondsSinceEpoch}',
          fullName: fullName,
          email: email,
          cpfCnpj: '',
          phone: '',
          role: 'CUSTOMER',
        );

    if (cached != null) {
      final merged = AuthUserProfile(
        userId: base.userId,
        fullName: (cached['fullName']?.isNotEmpty ?? false)
            ? cached['fullName']!
            : base.fullName,
        email: base.email,
        cpfCnpj: cached['cpfCnpj'] ?? base.cpfCnpj,
        phone: cached['phone'] ?? base.phone,
        role: base.role,
        establishmentId: base.establishmentId,
        employeeId: base.employeeId,
        mustChangePassword: base.mustChangePassword,
        token: base.token,
      );
      // Sync back to glow-api in case Fly.io machine restarted or load-balanced.
      try {
        final client = HttpClient()..connectionTimeout = const Duration(seconds: 5);
        final req = await client.putUrl(Uri.parse('$baseUrl/api/v1/auth/profile'));
        req.headers.contentType = ContentType.json;
        req.write(jsonEncode({
          'email': merged.email,
          'fullName': merged.fullName,
          'cpfCnpj': merged.cpfCnpj,
          'phone': merged.phone,
        }));
        await req.close();
        client.close();
      } catch (_) {}
      return merged;
    }

    return base;
  }
}
