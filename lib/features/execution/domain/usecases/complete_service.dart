import '../../../../core/errors/failures.dart';
import '../entities/service_execution.dart';
import '../repositories/execution_repository.dart';

class CompleteService {
  const CompleteService(this._repository);

  final ExecutionRepository _repository;

  Future<void> call(ServiceExecution execution) {
    if (execution.bookingId.trim().isEmpty) {
      throw const ValidationFailure('Reserva não informada.');
    }
    if (execution.signaturePath.trim().isEmpty) {
      throw const ValidationFailure('A assinatura do cliente é obrigatória.');
    }
    return _repository.complete(execution);
  }
}
