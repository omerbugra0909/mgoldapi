import '../../models/product_models.dart';
import 'api_client.dart';

class ProductService {
  Future<List<Product>> getAll(ApiClient client) {
    return client.get<List<Product>>(
      '/api/products',
      (json) => ((json as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(),
      authorized: false,
    );
  }

  Future<Product> getById(ApiClient client, int id) {
    return client.get<Product>(
      '/api/products/$id',
      (json) => Product.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<ProductPricePreview> getPricePreview(ApiClient client, int id) {
    return client.get<ProductPricePreview>(
      '/api/products/$id/price-preview',
      (json) => ProductPricePreview.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Product> create(ApiClient client, ProductPayload payload) {
    return client.post<Product>(
      '/api/products',
      payload.toJson(),
      (json) => Product.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<Product> update(ApiClient client, int id, ProductPayload payload) {
    return client.put<Product>(
      '/api/products/$id',
      payload.toJson(),
      (json) => Product.fromJson(json as Map<String, dynamic>),
    );
  }

  Future<void> delete(ApiClient client, int id) {
    return client.delete<Object?>(
      '/api/products/$id',
      (_) => null,
    );
  }
}
