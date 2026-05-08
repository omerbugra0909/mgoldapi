import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'screens/home_screen.dart';
import 'services/api/auth_service.dart';
import 'services/api/customer_service.dart';
import 'services/api/gold_price_service.dart';
import 'services/api/mgold_api.dart';
import 'services/api/product_service.dart';
import 'services/api/report_service.dart';
import 'services/api/transaction_service.dart';
import 'services/storage/api_settings_storage.dart';
import 'services/storage/token_storage.dart';

class MGoldApiApp extends StatefulWidget {
  const MGoldApiApp({super.key});

  @override
  State<MGoldApiApp> createState() => _MGoldApiAppState();
}

class _MGoldApiAppState extends State<MGoldApiApp> {
  late final TokenStorage _tokenStorage;
  late final ApiSettingsStorage _apiSettingsStorage;
  MGoldApi? _api;

  @override
  void initState() {
    super.initState();
    _tokenStorage = TokenStorage();
    _apiSettingsStorage = ApiSettingsStorage();
    _initializeApi();
  }

  Future<void> _initializeApi() async {
    final persistedBaseUrl = await _apiSettingsStorage.readBaseUrl();

    final api = MGoldApi(
      config: AppConfig.fromEnvironment(persistedBaseUrl: persistedBaseUrl),
      tokenStorage: _tokenStorage,
      authService: AuthService(),
      productService: ProductService(),
      customerService: CustomerService(),
      transactionService: TransactionService(),
      goldPriceService: GoldPriceService(),
      reportService: ReportService(),
    );

    await api.restoreSession();

    if (!mounted) {
      api.dispose();
      return;
    }

    setState(() {
      _api = api;
    });
  }

  @override
  void dispose() {
    _api?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final api = _api;

    return MaterialApp(
      title: 'MGold API Client',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme(
          brightness: Brightness.dark,
          primary: Color(0xFFFFC94A),
          onPrimary: Color(0xFF211503),
          secondary: Color(0xFFFFE38A),
          onSecondary: Color(0xFF2C1D03),
          error: Color(0xFFFF7A7A),
          onError: Colors.white,
          surface: Color(0xFF121A2B),
          onSurface: Color(0xFFF7F1E3),
          tertiary: Color(0xFF0E2A52),
          onTertiary: Colors.white,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF07111F),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          foregroundColor: Color(0xFFF7F1E3),
          elevation: 0,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF121A2B).withValues(alpha: 0.92),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(
              color: const Color(0xFFD4A74F).withValues(alpha: 0.16),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF0C1627),
          labelStyle: const TextStyle(color: Color(0xFFE2D0A0)),
          hintStyle: const TextStyle(color: Color(0xFF908062)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(
              color: const Color(0xFFFFC94A).withValues(alpha: 0.16),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(
              color: Color(0xFFFFC94A),
              width: 1.4,
            ),
          ),
        ),
        textTheme: const TextTheme(
          displaySmall: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: Color(0xFFF7F1E3),
            height: 1.1,
          ),
          headlineSmall: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFFF7F1E3),
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xFFF7F1E3),
          ),
          titleMedium: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFFE0D5BF),
          ),
          bodyLarge: TextStyle(
            fontSize: 15,
            color: Color(0xFFE4DCCB),
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: Color(0xFFC7BEAF),
          ),
        ),
      ),
      home: api == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : HomeScreen(api: api, apiSettingsStorage: _apiSettingsStorage),
    );
  }
}
