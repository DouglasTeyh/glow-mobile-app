import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'env.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  if (!Env.hasSupabaseConfig) {
    throw StateError(
      'Configure SUPABASE_URL e SUPABASE_ANON_KEY via --dart-define.',
    );
  }
  return Supabase.instance.client;
});
