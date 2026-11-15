import 'package:flutter_test/flutter_test.dart';
import 'package:glow/core/errors/failures.dart';
import 'package:glow/features/payment/domain/entities/checkout_quote.dart';
import 'package:glow/features/payment/domain/usecases/calculate_checkout_quote.dart';

void main() {
  const calculate = CalculateCheckoutQuote();

  group('CalculateCheckoutQuote — Absorbed by Salon (Default)', () {
    test('calcula sinal anti-no-show 20% via Pix sem taxa extra ao cliente', () {
      final quote = calculate(
        totalServiceCents: 7500,
        scope: PaymentScope.deposit20Percent,
        method: CheckoutPaymentMethod.pix,
        mode: FeePayerMode.absorbedBySalon,
      );

      expect(quote.totalServiceCents, 7500);
      expect(quote.targetBaseCents, 1500);
      expect(quote.remainingAtSalonCents, 6000);
      expect(quote.finalChargeCents, 1500);
      expect(quote.customerExtraFeeCents, 0);
      expect(quote.asaasEstimatedFeeCents, 199);
      expect(quote.glowNetProfitCents, 200);
      expect(quote.salonNetPayoutCents, 1101);
    });

    test('calcula pagamento integral 100% via Pix', () {
      final quote = calculate(
        totalServiceCents: 7500,
        scope: PaymentScope.full100Percent,
        method: CheckoutPaymentMethod.pix,
        mode: FeePayerMode.absorbedBySalon,
      );

      expect(quote.totalServiceCents, 7500);
      expect(quote.targetBaseCents, 7500);
      expect(quote.remainingAtSalonCents, 0);
      expect(quote.finalChargeCents, 7500);
      expect(quote.customerExtraFeeCents, 0);
      expect(quote.asaasEstimatedFeeCents, 199);
      expect(quote.glowNetProfitCents, 200);
      expect(quote.salonNetPayoutCents, 7101);
    });

    test('calcula cartão de crédito em 1 parcela e em 3 parcelas', () {
      final quote1x = calculate(
        totalServiceCents: 10000,
        scope: PaymentScope.full100Percent,
        method: CheckoutPaymentMethod.card,
        mode: FeePayerMode.absorbedBySalon,
        installments: 1,
      );

      expect(quote1x.finalChargeCents, 10000);
      expect(quote1x.customerExtraFeeCents, 0);
      expect(quote1x.asaasEstimatedFeeCents, 348);
      expect(quote1x.glowNetProfitCents, 200);
      expect(quote1x.salonNetPayoutCents, 9452);

      final quote3x = calculate(
        totalServiceCents: 10000,
        scope: PaymentScope.full100Percent,
        method: CheckoutPaymentMethod.card,
        mode: FeePayerMode.absorbedBySalon,
        installments: 3,
      );

      expect(quote3x.finalChargeCents, 10000);
      expect(quote3x.asaasEstimatedFeeCents, 398);
      expect(quote3x.glowNetProfitCents, 200);
      expect(quote3x.salonNetPayoutCents, 9402);
    });

    test('rejeita valor abaixo do piso mínimo de taxas', () {
      expect(
        () => calculate(
          totalServiceCents: 1000,
          scope: PaymentScope.deposit20Percent,
          method: CheckoutPaymentMethod.pix,
          mode: FeePayerMode.absorbedBySalon,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('CalculateCheckoutQuote — Hybrid Split & Pass to Client', () {
    test('Hybrid Split repassa apenas a taxa do gateway ao cliente', () {
      final quote = calculate(
        totalServiceCents: 7500,
        scope: PaymentScope.deposit20Percent,
        method: CheckoutPaymentMethod.pix,
        mode: FeePayerMode.hybridSplit,
      );

      expect(quote.finalChargeCents, 1699);
      expect(quote.customerExtraFeeCents, 199);
      expect(quote.asaasEstimatedFeeCents, 199);
      expect(quote.glowNetProfitCents, 200);
      expect(quote.salonNetPayoutCents, 1300);
    });

    test('Pass to Client aplica gross-up e salão recebe 100% da base', () {
      final quote = calculate(
        totalServiceCents: 10000,
        scope: PaymentScope.full100Percent,
        method: CheckoutPaymentMethod.card,
        mode: FeePayerMode.passToClient,
        installments: 1,
      );

      expect(quote.finalChargeCents, 10565);
      expect(quote.customerExtraFeeCents, 565);
      expect(quote.asaasEstimatedFeeCents, 365);
      expect(quote.glowNetProfitCents, 200);
      expect(quote.salonNetPayoutCents, 10000);
    });
  });
}

