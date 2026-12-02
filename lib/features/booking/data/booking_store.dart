import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Lightweight local persistence for the customer booking history.
///
/// The history used to live only in memory, so a cold start erased every
/// reservation. The records are plain JSON maps (same shape the UI already
/// consumes), which keeps this store schema-free and safe to evolve.
class BookingStore {
  const BookingStore._();

  static const _key = 'glow_bookings_history';

  static Future<List<Map<String, dynamic>>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  static Future<void> save(List<Map<String, dynamic>> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(items));
    } catch (_) {
      // Persistence must never break the booking flow.
    }
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }
}
