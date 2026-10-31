import '../entities/receipt.dart';

abstract interface class HistoryRepository {
  Future<List<Receipt>> listReceipts();

  Future<void> submitReview({
    required String bookingId,
    required int rating,
    String? comment,
  });
}
