import '../../models/gold_price_models.dart';
import 'api_client.dart';

class GoldPriceService {
  Future<List<GoldPrice>> getAll(ApiClient client) {
    return client.get<List<GoldPrice>>(
      '/api/goldprices',
      (json) => ((json as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(GoldPrice.fromJson)
          .toList(),
    );
  }

  Future<GoldPrice> getLatest(ApiClient client) {
    return client.get<GoldPrice>(
      '/api/goldprices/latest',
      (json) => GoldPrice.fromJson(json as Map<String, dynamic>),
    );
  }
}
