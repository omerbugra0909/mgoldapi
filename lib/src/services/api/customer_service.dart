import '../../models/customer_models.dart';
import 'api_client.dart';

class CustomerService {
  Future<List<Customer>> getAll(ApiClient client) {
    return client.get<List<Customer>>(
      '/api/customers',
      (json) => ((json as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Customer.fromJson)
          .toList(),
    );
  }

  Future<Customer> getById(ApiClient client, int id) {
    return client.get<Customer>(
      '/api/customers/$id',
      (json) => Customer.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Customer> create(ApiClient client, CustomerPayload payload) {
    return client.post<Customer>(
      '/api/customers',
      payload.toJson(),
      (json) => Customer.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Customer> update(ApiClient client, int id, CustomerPayload payload) {
    return client.put<Customer>(
      '/api/customers/$id',
      payload.toJson(),
      (json) => Customer.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Map<String, dynamic>> delete(ApiClient client, int id) {
    return client.delete<Map<String, dynamic>>(
      '/api/customers/$id',
      (json) => json as Map<String, dynamic>? ?? <String, dynamic>{},
    );
  }
}
