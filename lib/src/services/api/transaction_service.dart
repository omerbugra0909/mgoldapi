import '../../models/transaction_models.dart';
import 'api_client.dart';

class TransactionService {
  Future<List<TransactionRecord>> getAll(ApiClient client) {
    return client.get<List<TransactionRecord>>(
      '/api/transactions',
      (json) => ((json as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(TransactionRecord.fromJson)
          .toList(),
    );
  }

  Future<TransactionRecord> create(
    ApiClient client,
    TransactionPayload payload,
  ) {
    return client.post<TransactionRecord>(
      '/api/transactions',
      payload.toJson(),
      (json) => TransactionRecord.fromJson(json as Map<String, dynamic>),
    );
  }
}
