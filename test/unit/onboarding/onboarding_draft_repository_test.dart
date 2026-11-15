import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/database/app_database.dart';
import 'package:glow/features/onboarding/data/repositories/onboarding_draft_repository.dart';

void main() {
  late AppDatabase db;
  late OnboardingDraftRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = OnboardingDraftRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('salva e recupera rascunho de onboarding', () async {
    final draft = {
      'establishmentName': 'Salão Teste',
      'currentStep': 2,
    };

    await repo.saveDraft(draft);
    final loaded = await repo.loadDraft();

    expect(loaded, isNotNull);
    expect(loaded!['establishmentName'], 'Salão Teste');
    expect(loaded['currentStep'], 2);

    await repo.clearDraft();
    final afterClear = await repo.loadDraft();
    expect(afterClear, isNull);
  });
}

