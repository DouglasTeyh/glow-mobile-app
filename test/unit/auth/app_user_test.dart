import 'package:flutter_test/flutter_test.dart';
import 'package:glow/features/auth/domain/entities/app_user.dart';

void main() {
  test('AppUser instancia e valida campos de usuario corporativo', () {
    const user = AppUser(
      id: 'usr-1',
      email: 'lucas272006.studionoir@glow.com',
      fullName: 'Lucas P.',
      role: UserRole.professional,
      mustChangePassword: true,
      corporateEmail: 'lucas272006.studionoir@glow.com',
    );

    expect(user.id, 'usr-1');
    expect(user.role, UserRole.professional);
    expect(user.mustChangePassword, isTrue);

    final updated = user.copyWith(mustChangePassword: false);
    expect(updated.mustChangePassword, isFalse);
    expect(updated == user, isFalse);
  });
}
