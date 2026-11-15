import 'dart:convert';

import '../../../../core/database/app_database.dart';

class OnboardingDraftRepository {
  final AppDatabase _db;

  const OnboardingDraftRepository(this._db);

  Future<void> saveDraft(Map<String, dynamic> draftData) async {
    try {
      await _db.enqueueSyncOperation(
        entity: 'onboarding_draft',
        operation: 'SAVE_DRAFT',
        payloadMap: {
          'id': 'wizard_draft',
          'data': draftData,
        },
      );
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> loadDraft() async {
    try {
      final entries = await _db.getPendingSyncEntries();
      for (final entry in entries.reversed) {
        if (entry.entity == 'onboarding_draft') {
          final map = jsonDecode(entry.payload) as Map<String, dynamic>;
          if (map['id'] == 'wizard_draft' && map['data'] != null) {
            return Map<String, dynamic>.from(map['data'] as Map);
          }
        }
      }
    } catch (_) {}
    return null;
  }

  Future<void> clearDraft() async {
    try {
      await _db.enqueueSyncOperation(
        entity: 'onboarding_draft',
        operation: 'CLEAR_DRAFT',
        payloadMap: {
          'id': 'wizard_draft',
          'data': null,
        },
      );
    } catch (_) {}
  }
}

