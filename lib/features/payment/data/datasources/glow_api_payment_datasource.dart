import 'dart:convert';
import '../../../../core/config/env.dart';
import 'dart:io';

import '../../domain/entities/checkout_quote.dart';

class GlowApiPaymentDataSource {
  GlowApiPaymentDataSource({
    String? baseUrl,
  }) : baseUrl = baseUrl ?? '${Env.apiBaseUrl}/api/v1';

  final String baseUrl;

  Future<CheckoutQuote?> fetchQuote({
    required int totalServiceCents,
    PaymentScope scope = PaymentScope.deposit20Percent,
    CheckoutPaymentMethod method = CheckoutPaymentMethod.pix,
    FeePayerMode mode = FeePayerMode.absorbedBySalon,
    int installments = 1,
  }) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
      final request = await client.postUrl(Uri.parse('$baseUrl/payments/quote'));
      request.headers.contentType = ContentType.json;

      final body = {
        'baseServiceAmount': (totalServiceCents / 100.0).toStringAsFixed(2),
        'paymentScope': scope == PaymentScope.deposit20Percent
            ? 'DEPOSIT_20_PERCENT'
            : 'FULL_100_PERCENT',
        'paymentMethod': method == CheckoutPaymentMethod.pix
            ? 'PIX'
            : (method == CheckoutPaymentMethod.card ? 'CREDIT_CARD' : 'DEBIT_CARD'),
        'installments': installments,
        'feePayerMode': mode == FeePayerMode.absorbedBySalon
            ? 'ABSORBED_BY_SALON'
            : (mode == FeePayerMode.hybridSplit ? 'HYBRID_SPLIT' : 'PASS_TO_CLIENT'),
      };

      request.write(jsonEncode(body));
      final response = await request.close();
      if (response.statusCode == 200) {
        final respStr = await response.transform(utf8.decoder).join();
        final map = jsonDecode(respStr) as Map<String, dynamic>;

        int parseCents(dynamic val) {
          if (val == null) return 0;
          if (val is num) return (val * 100).round();
          final d = double.tryParse(val.toString()) ?? 0.0;
          return (d * 100).round();
        }

        return CheckoutQuote(
          totalServiceCents: parseCents(map['baseServiceAmount']),
          targetBaseCents: parseCents(map['targetBaseAmount']),
          remainingAtSalonCents: parseCents(map['remainingAtSalonAmount']),
          finalChargeCents: parseCents(map['finalChargeAmount']),
          customerExtraFeeCents: parseCents(map['customerExtraFee']),
          asaasEstimatedFeeCents: parseCents(map['asaasEstimatedFee']),
          glowNetProfitCents: parseCents(map['glowNetProfit']),
          salonNetPayoutCents: parseCents(map['salonNetPayout']),
          scope: scope,
          method: method,
          mode: mode,
          installments: installments,
        );
      }
    } catch (_) {
    }
    return null;
  }

  /// Returns the Asaas wallet linked to the establishment, when available.
  ///
  /// A wallet is only eligible for split when it is a real Asaas identifier;
  /// callers should treat `null` as "charge without split".
  Future<String?> fetchSalonWalletId(String establishmentId) async {
    try {
      final client = HttpClient()
        ..connectionTimeout = const Duration(seconds: 3);
      final request = await client.getUrl(
        Uri.parse('$baseUrl/establishments/$establishmentId'),
      );
      final response = await request.close();
      if (response.statusCode != 200) return null;
      final body = await response.transform(utf8.decoder).join();
      final map = jsonDecode(body) as Map<String, dynamic>;
      final wallet = map['asaasWalletId']?.toString();
      return (wallet != null && wallet.isNotEmpty) ? wallet : null;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> checkout({
    required String bookingId,
    required String establishmentId,
    required String salonWalletId,
    required String salonName,
    String? bookingDate,
    String? bookingTime,
    String? serviceId,
    String? serviceName,
    String? employeeCpf,
    required String customerName,
    required String customerEmail,
    required String customerCpfCnpj,
    required int totalServiceCents,
    PaymentScope scope = PaymentScope.deposit20Percent,
    CheckoutPaymentMethod method = CheckoutPaymentMethod.pix,
    FeePayerMode mode = FeePayerMode.absorbedBySalon,
    int installments = 1,
    Map<String, String>? cardData,
  }) async {
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final request = await client.postUrl(Uri.parse('$baseUrl/payments/checkout'));
      request.headers.contentType = ContentType.json;

      final body = {
        'bookingId': bookingId,
        'establishmentId': establishmentId,
        'salonWalletId': salonWalletId,
        'salonName': salonName,
        if (bookingDate != null) 'bookingDate': bookingDate,
        if (bookingTime != null) 'bookingTime': bookingTime,
        if (serviceId != null) 'serviceId': serviceId,
        if (serviceName != null) 'serviceName': serviceName,
        if (employeeCpf != null) 'employeeCpf': employeeCpf,
        'customerName': customerName,
        'customerEmail': customerEmail,
        'customerCpfCnpj': customerCpfCnpj,
        'baseServiceAmount': (totalServiceCents / 100.0).toStringAsFixed(2),
        'paymentScope': scope == PaymentScope.deposit20Percent
            ? 'DEPOSIT_20_PERCENT'
            : 'FULL_100_PERCENT',
        'paymentMethod': method == CheckoutPaymentMethod.pix
            ? 'PIX'
            : (method == CheckoutPaymentMethod.card ? 'CREDIT_CARD' : 'DEBIT_CARD'),
        'installments': installments,
        'feePayerMode': mode == FeePayerMode.absorbedBySalon
            ? 'ABSORBED_BY_SALON'
            : (mode == FeePayerMode.hybridSplit ? 'HYBRID_SPLIT' : 'PASS_TO_CLIENT'),
      };

      if (cardData != null && method == CheckoutPaymentMethod.card) {
        body['creditCard'] = {
          'holderName': cardData['holderName'] ?? customerName,
          'number': cardData['number'] ?? '',
          'expiryMonth': cardData['expiryMonth'] ?? '12',
          'expiryYear': cardData['expiryYear'] ?? '2028',
          'ccv': cardData['ccv'] ?? '123',
        };
      }

      request.write(jsonEncode(body));
      final response = await request.close();
      if (response.statusCode == 200) {
        final respStr = await response.transform(utf8.decoder).join();
        return jsonDecode(respStr) as Map<String, dynamic>;
      }
    } catch (_) {
    }
    return null;
  }
}

