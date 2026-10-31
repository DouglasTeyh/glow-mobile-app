import '../../../../core/errors/failures.dart';
import '../entities/counter_qr_code.dart';
import '../repositories/profile_repository.dart';

class GenerateCounterQrCode {
  const GenerateCounterQrCode(this._repository);

  final ProfileRepository _repository;

  Future<CounterQrCode> call(String establishmentId) {
    if (establishmentId.trim().isEmpty) {
      throw const ValidationFailure('Estabelecimento não informado.');
    }
    return _repository.generateCounterQrCode(establishmentId);
  }
}
