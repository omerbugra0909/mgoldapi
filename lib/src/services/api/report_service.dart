import '../../models/report_models.dart';
import 'api_client.dart';

class ReportService {
  Future<ProfitLossSummary> getProfitLossSummary(
    ApiClient client, {
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return client.get<ProfitLossSummary>(
      '/api/reports/profit-loss',
      (json) => ProfitLossSummary.fromJson(json as Map<String, dynamic>),
      queryParameters: {
        if (startDate != null) 'startDate': startDate.toUtc().toIso8601String(),
        if (endDate != null) 'endDate': endDate.toUtc().toIso8601String(),
      },
    );
  }
}
