import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../presentation/providers/auth_providers.dart';

class SocialAuthService {
  bool _initialized = false;

  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000';
    if (Platform.isAndroid) return 'http://10.0.2.2:8000';
    return 'http://127.0.0.1:8000';
  }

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

  Future<AuthUserProfile> _callSocialLoginBackend({
    required String provider,
    required String email,
    required String fullName,
    required String providerId,
  }) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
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

      if (res.statusCode == 200 || res.statusCode == 201) {
        final data = jsonDecode(body) as Map<String, dynamic>;
        return AuthUserProfile.fromJson(data);
      }
    } catch (_) {}

    return AuthUserProfile(
      userId: 'usr_${provider.toLowerCase()}_${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName,
      email: email,
      cpfCnpj: '',
      phone: '',
      role: 'CUSTOMER',
    );
  }
}
