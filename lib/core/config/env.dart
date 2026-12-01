import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;

abstract final class Env {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://baknbjagraizfchpdosq.supabase.co',
  );
  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJha25iamFncmFpemZjaHBkb3NxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODk0MDEyMTEsImV4cCI6MjEwNDk3NzIxMX0.6aJHHsY3wot5mnFx6nLe2eocmYbeDjns34hRw02b2XQ',
  );
  static const pixSandboxKey = String.fromEnvironment('PIX_SANDBOX_KEY');

  static const _rawApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://glow-api-verdant-stone-2553.fly.dev',
  );

  /// Base URL for `glow-api` (no trailing slash).
  /// Override in release/staging via `--dart-define=API_BASE_URL=https://...`.
  static String get apiBaseUrl {
    if (_rawApiBaseUrl.isNotEmpty) {
      return _rawApiBaseUrl.endsWith('/')
          ? _rawApiBaseUrl.substring(0, _rawApiBaseUrl.length - 1)
          : _rawApiBaseUrl;
    }
    if (!kIsWeb && Platform.isAndroid) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  static bool get hasSupabaseConfig =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
