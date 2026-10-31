import '../../../../core/errors/failures.dart';
import '../repositories/checkin_repository.dart';

class ValidateCheckin {
  const ValidateCheckin(this._repository);

  final CheckinRepository _repository;

  Future<void> call(String qrPayload) {
    if (qrPayload.trim().isEmpty) {
      throw const ValidationFailure('QR Code não reconhecido.');
    }
    return _repository.validateCheckin(qrPayload.trim());
  }
}
