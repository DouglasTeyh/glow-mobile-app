import '../entities/pix_charge.dart';

abstract interface class PaymentRepository {
  Future<PixCharge> createPixCharge(String bookingId);

  Future<void> confirmPixPayment(String txid);
}
