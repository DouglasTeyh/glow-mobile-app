enum PaymentScope {
  deposit20Percent,
  full100Percent,
}

enum CheckoutPaymentMethod {
  pix,
  card,
  debit,
}

enum FeePayerMode {
  absorbedBySalon,
  hybridSplit,
  passToClient,
}

class CheckoutQuote {
  const CheckoutQuote({
    required this.totalServiceCents,
    required this.targetBaseCents,
    required this.remainingAtSalonCents,
    required this.finalChargeCents,
    required this.customerExtraFeeCents,
    required this.asaasEstimatedFeeCents,
    required this.glowNetProfitCents,
    required this.salonNetPayoutCents,
    required this.scope,
    required this.method,
    required this.mode,
    required this.installments,
  });

  final int totalServiceCents;
  final int targetBaseCents;
  final int remainingAtSalonCents;
  final int finalChargeCents;
  final int customerExtraFeeCents;
  final int asaasEstimatedFeeCents;
  final int glowNetProfitCents;
  final int salonNetPayoutCents;
  final PaymentScope scope;
  final CheckoutPaymentMethod method;
  final FeePayerMode mode;
  final int installments;

  double get totalServiceAmount => totalServiceCents / 100.0;
  double get targetBaseAmount => targetBaseCents / 100.0;
  double get remainingAtSalonAmount => remainingAtSalonCents / 100.0;
  double get finalChargeAmount => finalChargeCents / 100.0;
  double get customerExtraFeeAmount => customerExtraFeeCents / 100.0;
  double get asaasEstimatedFeeAmount => asaasEstimatedFeeCents / 100.0;
  double get glowNetProfitAmount => glowNetProfitCents / 100.0;
  double get salonNetPayoutAmount => salonNetPayoutCents / 100.0;
}

