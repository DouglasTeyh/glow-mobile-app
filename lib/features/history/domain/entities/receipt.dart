class Receipt {
  const Receipt({
    required this.bookingId,
    required this.establishmentName,
    required this.serviceName,
    required this.performedAt,
    required this.totalCents,
    required this.depositCents,
    this.rating,
    this.reviewComment,
  });

  final String bookingId;
  final String establishmentName;
  final String serviceName;
  final DateTime performedAt;
  final int totalCents;
  final int depositCents;
  final int? rating;
  final String? reviewComment;
}
