class PixCharge {
  const PixCharge({
    required this.bookingId,
    required this.txid,
    required this.copyPaste,
    required this.qrPayload,
    required this.amountCents,
    required this.expiresAt,
  });

  final String bookingId;
  final String txid;
  final String copyPaste;
  final String qrPayload;
  final int amountCents;
  final DateTime expiresAt;
}
