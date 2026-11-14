import '../../../../core/errors/failures.dart';
import '../entities/pix_charge.dart';
import '../repositories/payment_repository.dart';

class CreatePixCharge {
  const CreatePixCharge(this._repository);

  final PaymentRepository _repository;

  Future<PixCharge> call(String bookingId) {
    if (bookingId.trim().isEmpty) {
      throw const ValidationFailure('Reserva não informada.');
    }
    return _repository.createPixCharge(bookingId);
  }

  /// Gera payload Pix Copia-e-Cola no padrão oficial EMVCo BRCode do BACEN
  /// com cálculo de checksum CRC16-CCITT (polinômio 0x1021).
  static String generateEmvBrCode({
    required int amountCents,
    required String merchantName,
    String merchantCity = 'PALMARES',
    String pixKey = 'douglas.tranquilino@pix.ifpe.edu.br',
    String txid = 'GLOWPIX01',
  }) {
    if (amountCents <= 0) {
      throw const ValidationFailure('Valor da cobrança Pix inválido.');
    }

    String emvField(String id, String value) {
      final length = value.length.toString().padLeft(2, '0');
      return '$id$length$value';
    }

    final gui = emvField('00', 'br.gov.bcb.pix');
    final keyField = emvField('01', pixKey.trim());
    final merchantAccount = emvField('26', '$gui$keyField');
    final amountFormatted = (amountCents / 100.0).toStringAsFixed(2);

    final sanitizedName = merchantName
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9 ]'), '')
        .trim();
    final safeName = sanitizedName.isEmpty
        ? 'GLOW SALON'
        : (sanitizedName.length > 25
              ? sanitizedName.substring(0, 25)
              : sanitizedName);

    final sanitizedCity = merchantCity
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9 ]'), '')
        .trim();
    final safeCity = sanitizedCity.isEmpty
        ? 'PALMARES'
        : (sanitizedCity.length > 15
              ? sanitizedCity.substring(0, 15)
              : sanitizedCity);

    final safeTxid = txid.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    final additionalData = emvField(
      '62',
      emvField('05', safeTxid.isEmpty ? 'GLOW01' : safeTxid),
    );

    final payloadWithoutCrc =
        '${emvField('00', '01')}'
        '$merchantAccount'
        '${emvField('52', '0000')}'
        '${emvField('53', '986')}'
        '${emvField('54', amountFormatted)}'
        '${emvField('58', 'BR')}'
        '${emvField('59', safeName)}'
        '${emvField('60', safeCity)}'
        '$additionalData'
        '6304';

    final crc = computeCrc16(payloadWithoutCrc);
    return '$payloadWithoutCrc$crc';
  }

  static String computeCrc16(String input) {
    var crc = 0xFFFF;
    for (var i = 0; i < input.length; i++) {
      crc ^= (input.codeUnitAt(i) << 8);
      for (var bit = 0; bit < 8; bit++) {
        if ((crc & 0x8000) != 0) {
          crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
        } else {
          crc = (crc << 1) & 0xFFFF;
        }
      }
    }
    return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
  }
}
