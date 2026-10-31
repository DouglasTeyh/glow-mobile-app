import '../../../../core/errors/failures.dart';
import '../entities/pix_charge.dart';
import '../repositories/payment_repository.dart';

class CreatePixCharge {
  const CreatePixCharge(this._repository);

  final PaymentRepository _repository;

  Future<PixCharge> call(String bookingId) {
    if (bookingId.trim().isEmpty) {
      throw const ValidationFailure('Reserva não informada.');
    }
    return _repository.createPixCharge(bookingId);
  }
}
