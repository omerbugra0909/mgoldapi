import 'package:flutter/foundation.dart';

import '../../config/app_config.dart';
import '../../models/auth_models.dart';
import '../../models/customer_models.dart';
import '../../models/gold_price_models.dart';
import '../../models/product_models.dart';
import '../../models/report_models.dart';
import '../../models/transaction_models.dart';
import '../storage/token_storage.dart';
import 'api_client.dart';
import 'auth_service.dart';
import 'customer_service.dart';
import 'gold_price_service.dart';
import 'product_service.dart';
import 'report_service.dart';
import 'transaction_service.dart';

class MGoldApi extends ChangeNotifier {
  MGoldApi({
    required AppConfig config,
    required TokenStorage tokenStorage,
    required this.authService,
    required this.productService,
    required this.customerService,
    required this.transactionService,
    required this.goldPriceService,
    required this.reportService,
  }) : _tokenStorage = tokenStorage,
       _config = config,
       _client = ApiClient(config: config, tokenStorage: tokenStorage);

  final TokenStorage _tokenStorage;
  final AuthService authService;
  final ProductService productService;
  final CustomerService customerService;
  final TransactionService transactionService;
  final GoldPriceService goldPriceService;
  final ReportService reportService;
  AppConfig _config;
  ApiClient _client;

  AuthSession? _session;

  AuthSession? get session => _session;
  bool get isAuthenticated => _session != null;
  AppConfig get config => _config;
  String get baseUrl => _config.baseUrl;

  Future<AuthSession?> restoreSession() async {
    _session = await _tokenStorage.readSession();
    notifyListeners();
    return _session;
  }

  Future<AuthSession> login({
    required String username,
    required String password,
  }) async {
    final session = await authService.login(
      _client,
      LoginRequest(username: username.trim(), password: password),
    );
    _session = session;
    await _tokenStorage.writeSession(session);
    notifyListeners();
    return session;
  }

  Future<AuthSession> register({
    required String username,
    required String fullName,
    required String password,
    required String role,
  }) async {
    final session = await authService.register(
      _client,
      RegisterRequest(
        username: username.trim(),
        fullName: fullName.trim(),
        password: password,
        role: role,
      ),
    );
    _session = session;
    await _tokenStorage.writeSession(session);
    notifyListeners();
    return session;
  }

  Future<int> probeConnection() => _client.probe();

  Future<AuthBootstrapStatus> getBootstrapStatus() =>
      authService.getBootstrapStatus(_client);

  Future<void> updateBaseUrl(String baseUrl) async {
    final nextConfig = _config.copyWith(baseUrl: baseUrl);
    if (nextConfig.baseUrl == _config.baseUrl) {
      return;
    }

    _client.close();
    _config = nextConfig;
    _client = ApiClient(config: _config, tokenStorage: _tokenStorage);
    _session = null;
    await _tokenStorage.clear();
    notifyListeners();
  }

  Future<void> logout() async {
    _session = null;
    await _tokenStorage.clear();
    notifyListeners();
  }

  Future<List<Product>> getProducts() => productService.getAll(_client);
  Future<ProductPricePreview> getPricePreview(int id) =>
      productService.getPricePreview(_client, id);
  Future<Product> createProduct(ProductPayload payload) =>
      productService.create(_client, payload);
  Future<Product> updateProduct(int id, ProductPayload payload) =>
      productService.update(_client, id, payload);
  Future<void> deleteProduct(int id) => productService.delete(_client, id);
  Future<List<Customer>> getCustomers() => customerService.getAll(_client);
  Future<List<TransactionRecord>> getTransactions() =>
      transactionService.getAll(_client);
  Future<GoldPrice> getLatestGoldPrice() => goldPriceService.getLatest(_client);
  Future<ProfitLossSummary> getProfitLossSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return reportService.getProfitLossSummary(
      _client,
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }
}
