import '../entities/service_execution.dart';

abstract interface class ExecutionRepository {
  Future<void> complete(ServiceExecution execution);
}
