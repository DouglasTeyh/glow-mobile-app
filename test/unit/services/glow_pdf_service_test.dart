import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/services/glow_pdf_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GlowPdfService — Emissão de Recibo & QR Balcão (RF12, RF13)', () {
    test('generateReceiptPdf gera documento com bytes válidos', () async {
      final bytes = await GlowPdfService.generateReceiptPdf(
        bookingId: 'BKG-TEST-123',
        salonName: 'Studio Noir Beleza',
        serviceTitle: 'Corte + Escova Modelada',
        professionalName: 'Lucas P.',
        dateTimeFormatted: 'Hoje às 10:30',
        totalAmount: 100.0,
        depositAmount: 20.0,
        customerName: 'Douglas Tranquilino',
        status: 'Concluído',
      );

      expect(bytes, isNotEmpty);
      expect(bytes.length, greaterThan(500));
      final header = String.fromCharCodes(bytes.sublist(0, 5));
      expect(header, equals('%PDF-'));
    });

    test('generateBalcaoQrPdf gera layout de totem para impressão física', () async {
      final bytes = await GlowPdfService.generateBalcaoQrPdf(
        salonName: 'Studio Noir Beleza & Estética',
        qrData: 'GLOW-BALCAO-STUDIO-NOIR-140',
        address: 'Rua da Aurora, 140 · Palmares, PE',
      );

      expect(bytes, isNotEmpty);
      expect(bytes.length, greaterThan(500));
      final header = String.fromCharCodes(bytes.sublist(0, 5));
      expect(header, equals('%PDF-'));
    });
  });
}
