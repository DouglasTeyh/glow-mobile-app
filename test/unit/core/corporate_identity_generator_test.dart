import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/utils/corporate_identity_generator.dart';

void main() {
  group('CorporateIdentityGenerator', () {
    test('gera credencial corporativa conforme formula do prompt', () {
      final email = CorporateIdentityGenerator.generateCorporateEmail(
        fullName: 'Lucas Pereira',
        birthDate: '27/04/2006',
        establishmentName: 'Studio Noir Beleza',
      );
      expect(email, 'lucas272006.studionoirbeleza@glow.com');
    });

    test('suporta formato ISO YYYY-MM-DD', () {
      final email = CorporateIdentityGenerator.generateCorporateEmail(
        fullName: 'Lucas',
        birthDate: '2006-04-27',
        establishmentName: 'Studio Noir Beleza',
      );
      expect(email, 'lucas272006.studionoirbeleza@glow.com');
    });

    test('remove acentos e caracteres especiais', () {
      final email = CorporateIdentityGenerator.generateCorporateEmail(
        fullName: 'Élida Conceição',
        birthDate: '05/11/1998',
        establishmentName: 'Clínica Glow & Estética!',
      );
      expect(email, 'elida051998.clinicaglowestetica@glow.com');
    });

    test('adiciona sufixo numerico em caso de colisao', () {
      final existing = {'lucas272006.studionoirbeleza@glow.com'};
      final email = CorporateIdentityGenerator.generateCorporateEmail(
        fullName: 'Lucas Silva',
        birthDate: '27/04/2006',
        establishmentName: 'Studio Noir Beleza',
        existingEmails: existing,
      );
      expect(email, 'lucas272006.studionoirbeleza1@glow.com');
    });
  });
}

