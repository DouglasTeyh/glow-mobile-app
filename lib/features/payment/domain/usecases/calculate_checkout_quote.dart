import '../../../../core/errors/failures.dart';
import '../entities/checkout_quote.dart';

class CalculateCheckoutQuote {
  const CalculateCheckoutQuote();

  CheckoutQuote call({
    required int totalServiceCents,
    PaymentScope scope = PaymentScope.deposit20Percent,
    CheckoutPaymentMethod method = CheckoutPaymentMethod.pix,
    FeePayerMode mode = FeePayerMode.absorbedBySalon,
    int installments = 1,
    int glowFixedFeeCents = 200,
    int pixFeeCents = 199,
  }) {
    if (totalServiceCents <= 0) {
      throw const ValidationFailure('O valor do serviço deve ser maior que zero.');
    }
    if (installments < 1 || installments > 6) {
      throw const ValidationFailure('O número de parcelas deve ser entre 1 e 6.');
    }

    final targetBaseCents = scope == PaymentScope.deposit20Percent
        ? (totalServiceCents * 20) ~/ 100
        : totalServiceCents;

    final remainingAtSalonCents = totalServiceCents - targetBaseCents;

    final int fixedGatewayFeeCents;
    final double pctGatewayFee;

    switch (method) {
      case CheckoutPaymentMethod.pix:
        fixedGatewayFeeCents = pixFeeCents;
        pctGatewayFee = 0.0;
      case CheckoutPaymentMethod.card:
        fixedGatewayFeeCents = 49;
        pctGatewayFee = installments <= 1 ? 0.0299 : 0.0349;
      case CheckoutPaymentMethod.debit:
        fixedGatewayFeeCents = 35;
        pctGatewayFee = 0.0189;
    }

    final int finalChargeCents;
    final int customerExtraFeeCents;
    final int asaasEstimatedFeeCents;
    final int salonNetPayoutCents;

    switch (mode) {
      case FeePayerMode.absorbedBySalon:
        finalChargeCents = targetBaseCents;
        customerExtraFeeCents = 0;
        asaasEstimatedFeeCents =
            (finalChargeCents * pctGatewayFee).round() + fixedGatewayFeeCents;
        final requiredMin = asaasEstimatedFeeCents + glowFixedFeeCents;
        if (finalChargeCents <= requiredMin) {
          throw const ValidationFailure(
            'O valor da cobrança é insuficiente para cobrir as taxas do gateway e da plataforma.',
          );
        }
        salonNetPayoutCents =
            finalChargeCents - asaasEstimatedFeeCents - glowFixedFeeCents;

      case FeePayerMode.hybridSplit:
        finalChargeCents = targetBaseCents + fixedGatewayFeeCents;
        customerExtraFeeCents = finalChargeCents - targetBaseCents;
        asaasEstimatedFeeCents =
            (finalChargeCents * pctGatewayFee).round() + fixedGatewayFeeCents;
        salonNetPayoutCents =
            finalChargeCents - asaasEstimatedFeeCents - glowFixedFeeCents;

      case FeePayerMode.passToClient:
        final numerator = targetBaseCents + glowFixedFeeCents + fixedGatewayFeeCents;
        final denominator = 1.0 - pctGatewayFee;
        finalChargeCents = (numerator / denominator).round();
        customerExtraFeeCents = finalChargeCents - targetBaseCents;
        asaasEstimatedFeeCents =
            (finalChargeCents * pctGatewayFee).round() + fixedGatewayFeeCents;
        salonNetPayoutCents =
            finalChargeCents - asaasEstimatedFeeCents - glowFixedFeeCents;
    }

    return CheckoutQuote(
      totalServiceCents: totalServiceCents,
      targetBaseCents: targetBaseCents,
      remainingAtSalonCents: remainingAtSalonCents,
      finalChargeCents: finalChargeCents,
      customerExtraFeeCents: customerExtraFeeCents,
      asaasEstimatedFeeCents: asaasEstimatedFeeCents,
      glowNetProfitCents: glowFixedFeeCents,
      salonNetPayoutCents: salonNetPayoutCents,
      scope: scope,
      method: method,
      mode: mode,
      installments: installments,
    );
  }
}

