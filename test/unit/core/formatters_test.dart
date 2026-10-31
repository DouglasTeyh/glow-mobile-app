import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/utils/formatters.dart';

void main() {
  group('Formatters', () {
    test('formata centavos como moeda brasileira', () {
      expect(Formatters.currencyFromCents(8000), contains('80,00'));
    });

    test('formata duração em minutos e horas', () {
      expect(Formatters.duration(45), '45min');
      expect(Formatters.duration(60), '1h');
      expect(Formatters.duration(90), '1h 30min');
    });

    test('formata data e hora', () {
      final value = DateTime(2026, 10, 26, 9, 41);
      expect(Formatters.date(value), '26/10/2026');
      expect(Formatters.time(value), '09:41');
      expect(Formatters.dateTime(value), '26/10/2026 09:41');
    });
  });
}
