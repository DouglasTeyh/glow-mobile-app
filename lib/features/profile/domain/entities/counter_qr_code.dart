class CounterQrCode {
  const CounterQrCode({
    required this.establishmentId,
    required this.payload,
    required this.generatedAt,
  });

  final String establishmentId;
  final String payload;
  final DateTime generatedAt;
}
