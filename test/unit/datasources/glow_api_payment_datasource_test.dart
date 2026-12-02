import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glow/features/payment/data/datasources/glow_api_payment_datasource.dart';
import 'package:glow/features/payment/domain/entities/checkout_quote.dart';

void main() {
  group('GlowApiPaymentDataSource', () {
    late HttpServer server;
    late String baseUrl;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      baseUrl = 'http://${server.address.address}:${server.port}/api/v1';
    });

    tearDown(() async {
      await server.close(force: true);
    });

    test('fetchQuote serializa request e deserializa CheckoutQuote com sucesso', () async {
      server.listen((HttpRequest request) async {
        expect(request.uri.path, '/api/v1/payments/quote');
        final bodyStr = await utf8.decoder.bind(request).join();
        final bodyJson = jsonDecode(bodyStr) as Map<String, dynamic>;
        expect(bodyJson['paymentScope'], 'DEPOSIT_20_PERCENT');
        expect(bodyJson['paymentMethod'], 'PIX');

        final responsePayload = {
          'baseServiceAmount': '75.00',
          'targetBaseAmount': '15.00',
          'remainingAtSalonAmount': '60.00',
          'customerExtraFee': '0.00',
          'finalChargeAmount': '15.00',
          'asaasEstimatedFee': '1.99',
          'glowNetProfit': '2.00',
          'salonNetPayout': '11.01',
        };

        request.response.statusCode = HttpStatus.ok;
        request.response.headers.contentType = ContentType.json;
        request.response.write(jsonEncode(responsePayload));
        await request.response.close();
      });

      final dataSource = GlowApiPaymentDataSource(baseUrl: baseUrl);
      final quote = await dataSource.fetchQuote(
        totalServiceCents: 7500,
        scope: PaymentScope.deposit20Percent,
        method: CheckoutPaymentMethod.pix,
      );

      expect(quote, isNotNull);
      expect(quote!.totalServiceCents, 7500);
      expect(quote.targetBaseCents, 1500);
      expect(quote.finalChargeCents, 1500);
      expect(quote.customerExtraFeeCents, 0);
      expect(quote.asaasEstimatedFeeCents, 199);
      expect(quote.glowNetProfitCents, 200);
      expect(quote.salonNetPayoutCents, 1101);
    });

    test('checkout serializa payload completo e retorna confirmacao de transacao Asaas', () async {
      server.listen((HttpRequest request) async {
        expect(request.uri.path, '/api/v1/payments/checkout');
        final bodyStr = await utf8.decoder.bind(request).join();
        final bodyJson = jsonDecode(bodyStr) as Map<String, dynamic>;
        expect(bodyJson['bookingId'], 'bk-999');
        expect(bodyJson['creditCard'], isNotNull);
        expect(bodyJson['creditCard']['holderName'], 'Douglas T');

        final responsePayload = {
          'paymentId': 'pay_asaas_12345',
          'status': 'CONFIRMED',
          'netValue': 11.01,
          'pixQrCode': null,
          'pixCopiaECola': null,
        };

        request.response.statusCode = HttpStatus.ok;
        request.response.headers.contentType = ContentType.json;
        request.response.write(jsonEncode(responsePayload));
        await request.response.close();
      });

      final dataSource = GlowApiPaymentDataSource(baseUrl: baseUrl);
      final res = await dataSource.checkout(
        bookingId: 'bk-999',
        establishmentId: 'est_salon_1',
        salonWalletId: 'wal_noir_001',
        salonName: 'Studio Noir',
        customerName: 'Douglas T',
        customerEmail: 'douglas@glow.app',
        customerCpfCnpj: '05689123400',
        totalServiceCents: 7500,
        scope: PaymentScope.full100Percent,
        method: CheckoutPaymentMethod.card,
        cardData: {
          'holderName': 'Douglas T',
          'number': '4111111111111111',
          'expiryMonth': '12',
          'expiryYear': '2028',
          'ccv': '123',
        },
      );

      expect(res, isNotNull);
      expect(res!['paymentId'], 'pay_asaas_12345');
      expect(res['status'], 'CONFIRMED');
    });

    test('retorna null graciosamente quando backend estiver offline', () async {
      final dataSource = GlowApiPaymentDataSource(baseUrl: 'http://127.0.0.1:59999/api/v1');
      final quote = await dataSource.fetchQuote(totalServiceCents: 5000);
      expect(quote, isNull);

      final checkoutRes = await dataSource.checkout(
        bookingId: 'bk-0',
        establishmentId: 'est_salon_1',
        salonWalletId: 'w-0',
        salonName: 'S',
        customerName: 'C',
        customerEmail: 'e@g.com',
        customerCpfCnpj: '000',
        totalServiceCents: 5000,
      );
      expect(checkoutRes, isNull);
    });
  });
}

