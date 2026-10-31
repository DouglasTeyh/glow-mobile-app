import '../entities/receipt.dart';
import '../repositories/history_repository.dart';

class ListReceipts {
  const ListReceipts(this._repository);

  final HistoryRepository _repository;

  Future<List<Receipt>> call() => _repository.listReceipts();
}
