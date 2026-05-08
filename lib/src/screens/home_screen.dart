import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../models/auth_models.dart';
import '../models/product_models.dart';
import '../services/api/api_exception.dart';
import '../services/api/mgold_api.dart';
import '../services/storage/api_settings_storage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.api,
    required this.apiSettingsStorage,
  });

  final MGoldApi api;
  final ApiSettingsStorage apiSettingsStorage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _panelColor = Color(0xFF121A2B);
  static const _softPanelColor = Color(0xFF0C1627);
  static const _gold = Color(0xFFFFC94A);
  static const _goldSoft = Color(0xFFFFE38A);
  static const _silver = Color(0xFFD7E2F2);
  static const _silverSoft = Color(0xFFF4F8FF);
  static const _diamond = Color(0xFF7ED8FF);
  static const _diamondSoft = Color(0xFFD8F5FF);
  static const _textMain = Color(0xFFF7F1E3);
  static const _textMuted = Color(0xFFC7BEAF);

  late final TextEditingController _baseUrlController;
  late final TextEditingController _registerUsernameController;
  late final TextEditingController _registerFullNameController;
  late final TextEditingController _registerPasswordController;

  bool _loading = false;
  bool _requiresSetup = false;
  bool _isError = false;
  String? _message;
  List<Product> _products = const [];

  List<String> get _recommendedBaseUrls => AppConfig.recommendedBaseUrls();
  AuthSession? get _session => widget.api.session;
  bool get _canWrite =>
      _session != null &&
      (_session!.role.toLowerCase() == 'admin' ||
          _session!.role.toLowerCase() == 'employee');
  bool get _canDelete => _session?.role.toLowerCase() == 'admin';

  @override
  void initState() {
    super.initState();
    _baseUrlController = TextEditingController(text: widget.api.baseUrl);
    _registerUsernameController = TextEditingController();
    _registerFullNameController = TextEditingController();
    _registerPasswordController = TextEditingController();
    _bootstrap();
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _registerUsernameController.dispose();
    _registerFullNameController.dispose();
    _registerPasswordController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    await _refreshBootstrapStatus(showLoadingState: false);
    await _loadProducts();
  }

  Future<void> _refreshBootstrapStatus({bool showLoadingState = true}) async {
    if (showLoadingState) {
      _setLoading(true, clearMessage: true);
    }

    try {
      final status = await widget.api.getBootstrapStatus();
      if (!mounted) {
        return;
      }

      setState(() {
        _requiresSetup = status.requiresSetup;
      });
    } on ApiException catch (error) {
      _showApiError(error);
    } finally {
      if (showLoadingState) {
        _setLoading(false);
      }
    }
  }

  Future<void> _saveBaseUrl() async {
    final rawValue = _baseUrlController.text.trim();
    if (!_isValidBaseUrl(rawValue)) {
      _showMessage(
        'Gecerli bir API adresi girin. Ornek: https://api.ornek.com',
        isError: true,
      );
      return;
    }

    _setLoading(true, clearMessage: true);

    try {
      await widget.apiSettingsStorage.writeBaseUrl(rawValue);
      await widget.api.updateBaseUrl(rawValue);
      _products = const [];
      await _refreshBootstrapStatus(showLoadingState: false);
      await _loadProducts(showLoadingState: false);
      _showMessage('API adresi guncellendi: ${widget.api.baseUrl}');
    } on ApiException catch (error) {
      _showApiError(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _probeConnection() async {
    final rawValue = _baseUrlController.text.trim();
    if (!_isValidBaseUrl(rawValue)) {
      _showMessage(
        'Gecerli bir API adresi girin. Ornek: https://api.ornek.com',
        isError: true,
      );
      return;
    }

    _setLoading(true, clearMessage: true);

    try {
      if (rawValue != widget.api.baseUrl) {
        await widget.apiSettingsStorage.writeBaseUrl(rawValue);
        await widget.api.updateBaseUrl(rawValue);
      }

      final statusCode = await widget.api.probeConnection();
      await _refreshBootstrapStatus(showLoadingState: false);
      _showMessage(
        'Sunucuya ulasildi. HTTP durum kodu: $statusCode, adres: ${widget.api.baseUrl}',
      );
    } on ApiException catch (error) {
      _showApiError(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadProducts({bool showLoadingState = true}) async {
    if (showLoadingState) {
      _setLoading(true, clearMessage: true);
    } else if (mounted) {
      setState(() {
        _message = null;
      });
    }

    try {
      final products = await _loadProductsWithFallback();
      if (!mounted) {
        return;
      }

      setState(() {
        _products = products;
      });
    } on ApiException catch (error) {
      _showApiError(error);
    } finally {
      if (showLoadingState) {
        _setLoading(false);
      }
    }
  }

  Future<List<Product>> _loadProductsWithFallback() async {
    try {
      return await widget.api.getProducts();
    } on ApiException catch (initialError, initialStackTrace) {
      final candidates = _recommendedBaseUrls
          .where((url) => url != widget.api.baseUrl)
          .toList();

      for (final candidate in candidates) {
        try {
          await widget.api.updateBaseUrl(candidate);
          await widget.apiSettingsStorage.writeBaseUrl(candidate);
          _baseUrlController.text = widget.api.baseUrl;
          await _refreshBootstrapStatus(showLoadingState: false);
          return await widget.api.getProducts();
        } on ApiException {
          continue;
        }
      }

      Error.throwWithStackTrace(initialError, initialStackTrace);
    }
  }

  Future<void> _registerInitialAdmin() async {
    final username = _registerUsernameController.text.trim();
    final fullName = _registerFullNameController.text.trim();
    final password = _registerPasswordController.text;

    if (username.isEmpty || fullName.isEmpty || password.isEmpty) {
      _showMessage('Ilk yonetici icin tum alanlari doldurun.', isError: true);
      return;
    }

    _setLoading(true, clearMessage: true);

    try {
      final session = await widget.api.register(
        username: username,
        fullName: fullName,
        password: password,
        role: 'Admin',
      );
      _registerPasswordController.clear();
      await _refreshBootstrapStatus(showLoadingState: false);
      await _loadProducts(showLoadingState: false);
      _showMessage(
        'Ilk yonetici olusturuldu: ${session.fullName} (${session.role.toUpperCase()})',
      );
    } on ApiException catch (error) {
      _showApiError(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _logout() async {
    _setLoading(true, clearMessage: true);
    try {
      await widget.api.logout();
      await _refreshBootstrapStatus(showLoadingState: false);
      _showMessage('Oturum kapatildi.');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _createProduct() async {
    final payload = await _showProductDialog();
    if (payload == null) {
      return;
    }

    _setLoading(true, clearMessage: true);
    try {
      final created = await widget.api.createProduct(payload);
      await _loadProducts(showLoadingState: false);
      _showMessage('Urun eklendi: ${created.name}');
    } on ApiException catch (error) {
      _showApiError(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _editProduct(Product product) async {
    final payload = await _showProductDialog(product: product);
    if (payload == null) {
      return;
    }

    _setLoading(true, clearMessage: true);
    try {
      final updated = await widget.api.updateProduct(product.id, payload);
      await _loadProducts(showLoadingState: false);
      _showMessage('Urun guncellendi: ${updated.name}');
    } on ApiException catch (error) {
      _showApiError(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _deleteProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _panelColor,
        title: const Text('Urunu sil'),
        content: Text(
          '${product.name} kalici olarak silinsin mi?',
          style: const TextStyle(color: _textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgec'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      return;
    }

    _setLoading(true, clearMessage: true);
    try {
      await widget.api.deleteProduct(product.id);
      await _loadProducts(showLoadingState: false);
      _showMessage('Urun silindi: ${product.name}');
    } on ApiException catch (error) {
      _showApiError(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<ProductPayload?> _showProductDialog({Product? product}) {
    final nameController = TextEditingController(text: product?.name ?? '');
    final weightController = TextEditingController(
      text: _formatNumber(product?.weight ?? 0),
    );
    final purityController = TextEditingController(
      text: _formatNumber(product?.purityRate ?? 1),
    );
    final laborCostController = TextEditingController(
      text: _formatNumber(product?.laborCost ?? 0),
    );
    final laborPercentController = TextEditingController(
      text: _formatNumber(product?.laborCostPercentage ?? 0),
    );
    final additionalCostController = TextEditingController(
      text: _formatNumber(product?.additionalCost ?? 0),
    );
    final profitMarginController = TextEditingController(
      text: _formatNumber(product?.profitMarginPercentage ?? 0),
    );
    final purchasePriceController = TextEditingController(
      text: _formatNumber(product?.purchasePrice ?? 0),
    );
    final salePriceController = TextEditingController(
      text: _formatNumber(product?.salePrice ?? 0),
    );
    final stockController = TextEditingController(
      text: (product?.stockQuantity ?? 0).toString(),
    );
    var selectedType = product?.type ?? ProductType.gold;
    final formKey = GlobalKey<FormState>();

    return showDialog<ProductPayload>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          backgroundColor: _panelColor,
          title: Text(product == null ? 'Urun ekle' : 'Urun guncelle'),
          content: SizedBox(
            width: 540,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Urun adi'),
                      validator: (value) =>
                          _validateRequired(value, 'Urun adi'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ProductType>(
                      initialValue: selectedType,
                      decoration: const InputDecoration(labelText: 'Tur'),
                      items: ProductType.values
                          .map(
                            (type) => DropdownMenuItem(
                              value: type,
                              child: Text(_typeLabel(type)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        setLocalState(() {
                          selectedType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    _buildNumberField(
                      controller: weightController,
                      label: 'Agirlik (gr)',
                    ),
                    const SizedBox(height: 12),
                    _buildNumberField(
                      controller: purityController,
                      label: 'Saflik orani (0-1)',
                    ),
                    const SizedBox(height: 12),
                    _buildNumberField(
                      controller: laborCostController,
                      label: 'Iscilik maliyeti',
                    ),
                    const SizedBox(height: 12),
                    _buildNumberField(
                      controller: laborPercentController,
                      label: 'Iscilik yuzdesi',
                    ),
                    const SizedBox(height: 12),
                    _buildNumberField(
                      controller: additionalCostController,
                      label: 'Ek maliyet',
                    ),
                    const SizedBox(height: 12),
                    _buildNumberField(
                      controller: profitMarginController,
                      label: 'Kar marji yuzdesi',
                    ),
                    const SizedBox(height: 12),
                    _buildNumberField(
                      controller: purchasePriceController,
                      label: 'Alis fiyati',
                    ),
                    const SizedBox(height: 12),
                    _buildNumberField(
                      controller: salePriceController,
                      label: 'Satis fiyati',
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: stockController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stok adedi',
                      ),
                      validator: (value) {
                        if (_validateRequired(value, 'Stok adedi')
                            case final error? when error.isNotEmpty) {
                          return error;
                        }

                        if (int.tryParse(value!.trim()) == null) {
                          return 'Gecerli bir tam sayi girin.';
                        }

                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Vazgec'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                Navigator.of(context).pop(
                  ProductPayload(
                    name: nameController.text.trim(),
                    type: selectedType,
                    weight: _parseDouble(weightController.text),
                    purityRate: _parseDouble(purityController.text),
                    laborCost: _parseDouble(laborCostController.text),
                    laborCostPercentage: _parseDouble(
                      laborPercentController.text,
                    ),
                    additionalCost: _parseDouble(additionalCostController.text),
                    profitMarginPercentage: _parseDouble(
                      profitMarginController.text,
                    ),
                    purchasePrice: _parseDouble(purchasePriceController.text),
                    salePrice: _parseDouble(salePriceController.text),
                    stockQuantity: int.parse(stockController.text.trim()),
                  ),
                );
              },
              child: Text(product == null ? 'Ekle' : 'Guncelle'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      nameController.dispose();
      weightController.dispose();
      purityController.dispose();
      laborCostController.dispose();
      laborPercentController.dispose();
      additionalCostController.dispose();
      profitMarginController.dispose();
      purchasePriceController.dispose();
      salePriceController.dispose();
      stockController.dispose();
    });
  }

  bool _isValidBaseUrl(String value) {
    final parsedUri = Uri.tryParse(value);
    return parsedUri != null &&
        (parsedUri.scheme == 'http' || parsedUri.scheme == 'https') &&
        parsedUri.host.isNotEmpty;
  }

  void _setLoading(bool value, {bool clearMessage = false}) {
    if (!mounted) {
      return;
    }

    setState(() {
      _loading = value;
      if (clearMessage) {
        _message = null;
      }
    });
  }

  void _showApiError(ApiException error) {
    _showMessage(
      error.errors.isEmpty
          ? error.message
          : '${error.message}\n${error.errors.join('\n')}',
      isError: true,
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) {
      return;
    }

    setState(() {
      _message = message;
      _isError = isError;
    });
  }

  String? _validateRequired(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label gerekli.';
    }

    return null;
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        if (_validateRequired(value, label) case final error?
            when error.isNotEmpty) {
          return error;
        }

        if (double.tryParse(value!.trim().replaceAll(',', '.')) == null) {
          return 'Gecerli bir sayi girin.';
        }

        return null;
      },
    );
  }

  double _parseDouble(String value) =>
      double.parse(value.trim().replaceAll(',', '.'));

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 860;

        return Scaffold(
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF08101D),
                  Color(0xFF07111F),
                  Color(0xFF0D1C32),
                ],
              ),
            ),
            child: SafeArea(
              child: RefreshIndicator(
                onRefresh: _loadProducts,
                child: ListView(
                  padding: EdgeInsets.all(isCompact ? 14 : 20),
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    _buildHeroSection(context, isCompact: isCompact),
                    const SizedBox(height: 18),
                    _buildApiPanel(context, isCompact: isCompact),
                    if (_requiresSetup || _session != null) ...[
                      const SizedBox(height: 18),
                      _buildAuthPanel(context, isCompact: isCompact),
                    ],
                    const SizedBox(height: 18),
                    _buildProductsPanel(context, isCompact: isCompact),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroSection(BuildContext context, {required bool isCompact}) {
    final count = _products.length;
    final totalStock = _products.fold<int>(
      0,
      (sum, product) => sum + product.stockQuantity,
    );
    final totalSalesValue = _products.fold<double>(
      0,
      (sum, product) => sum + (product.salePrice * product.stockQuantity),
    );

    return Container(
      padding: EdgeInsets.all(isCompact ? 18 : 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF10213B), Color(0xFF0D182A), Color(0xFF0A1322)],
        ),
        border: Border.all(color: _gold.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _gold.withValues(alpha: 0.24)),
            ),
            child: const Text(
              'MGold CRUD Panel',
              style: TextStyle(color: _goldSoft, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Urun ekle, guncelle ve sil akislarini tek ekranda yonet.',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: isCompact ? 26 : 34),
          ),
          const SizedBox(height: 12),
          const Text(
            'Okuma herkese acik, yazma islemleri ise oturum ve role gore dogrudan API ile calisir.',
            style: TextStyle(color: _textMuted, fontSize: 15, height: 1.45),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildStatCard(
                'Urun Cesidi',
                count.toString(),
                'Aktif listelenen',
              ),
              _buildStatCard(
                'Toplam Stok',
                totalStock.toString(),
                'Tum urunler',
              ),
              _buildStatCard(
                'Stok Degeri',
                _formatCurrency(totalSalesValue, compact: true),
                'Tahmini satis toplami',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, String caption) {
    return Container(
      width: 220,
      constraints: const BoxConstraints(minWidth: 160),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _goldSoft,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: _textMain,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            caption,
            style: const TextStyle(color: _textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildApiPanel(BuildContext context, {required bool isCompact}) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isCompact ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'API baglantisi',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            const Text(
              'Adres degistir, baglantiyi test et ve urun listesini yenile.',
              style: TextStyle(color: _textMuted),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _baseUrlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'API adresi',
                hintText: 'https://api.ornek.com',
                prefixIcon: Icon(Icons.language_outlined),
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: _loading ? null : _saveBaseUrl,
                  icon: const Icon(Icons.save_outlined),
                  label: const Text('Kaydet ve yukle'),
                ),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _loadProducts,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Yenile'),
                ),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _probeConnection,
                  icon: const Icon(Icons.wifi_tethering_outlined),
                  label: const Text('Baglantiyi test et'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _recommendedBaseUrls
                  .map(
                    (url) => ActionChip(
                      backgroundColor: _softPanelColor,
                      side: BorderSide(color: _gold.withValues(alpha: 0.14)),
                      label: Text(
                        url,
                        style: const TextStyle(color: _textMain),
                      ),
                      onPressed: _loading
                          ? null
                          : () {
                              _baseUrlController.text = url;
                            },
                    ),
                  )
                  .toList(),
            ),
            if (_message != null) ...[
              const SizedBox(height: 14),
              _buildMessageBox(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAuthPanel(BuildContext context, {required bool isCompact}) {
    final session = _session;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(isCompact ? 16 : 20),
        child: session == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Ilk yonetici kurulumu',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Veritabaninda henuz kullanici yok. Ilk kullanici Admin olarak olusturulacak.',
                    style: TextStyle(color: _textMuted),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _registerFullNameController,
                    decoration: const InputDecoration(
                      labelText: 'Ad soyad',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _registerUsernameController,
                    decoration: const InputDecoration(
                      labelText: 'Kullanici adi',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _registerPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Sifre',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _loading ? null : _registerInitialAdmin,
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                    label: const Text('Ilk yoneticiyi olustur'),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aktif oturum',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildMiniBadge(session.fullName),
                      _buildMiniBadge(session.username),
                      _buildMiniBadge(session.role.toUpperCase()),
                      _buildMiniBadge(
                        'Bitis: ${session.expiresAtUtc.toLocal().toString().substring(0, 16)}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Admin: ekle/guncelle/sil. Employee: ekle/guncelle. Viewer: sadece listeleme.',
                    style: TextStyle(color: _textMuted),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _loading ? null : _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Cikis yap'),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildProductsPanel(BuildContext context, {required bool isCompact}) {
    return Container(
      decoration: BoxDecoration(
        color: _panelColor.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: _gold.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Urunler',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_products.length} kayit listeleniyor',
                        style: const TextStyle(color: _textMuted),
                      ),
                    ],
                  ),
                ),
                if (_canWrite)
                  FilledButton.icon(
                    onPressed: _loading ? null : _createProduct,
                    icon: const Icon(Icons.add),
                    label: const Text('Urun ekle'),
                  ),
              ],
            ),
            if (!_canWrite) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Urun listesi herkese acik. Yonetim islemleri yalnizca yetkili oturumla gorunur.',
                  style: TextStyle(color: _textMuted),
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_products.isEmpty)
              _buildEmptyState(context)
            else if (isCompact)
              _buildMobileProductList()
            else
              _buildProductTable(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBox(BuildContext context) {
    final color = _isError ? Theme.of(context).colorScheme.error : _goldSoft;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(_message!, style: TextStyle(color: color, height: 1.4)),
    );
  }

  Widget _buildProductTable(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Theme(
          data: Theme.of(
            context,
          ).copyWith(dividerColor: _gold.withValues(alpha: 0.08)),
          child: DataTable(
            headingRowColor: WidgetStatePropertyAll(
              _gold.withValues(alpha: 0.10),
            ),
            columns: const [
              DataColumn(label: Text('ID')),
              DataColumn(label: Text('URUN')),
              DataColumn(label: Text('TUR')),
              DataColumn(label: Text('AGIRLIK')),
              DataColumn(label: Text('STOK')),
              DataColumn(label: Text('ALIS')),
              DataColumn(label: Text('SATIS')),
              DataColumn(label: Text('ONERILEN')),
              DataColumn(label: Text('ISLEM')),
            ],
            rows: _products.map(_buildProductRow).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileProductList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _products.map(_buildMobileProductCard).toList(),
    );
  }

  Widget _buildMobileProductCard(Product product) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _panelColor.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _gold.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name,
            style: const TextStyle(
              color: _textMain,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTypeBadge(product.type),
              _buildMiniBadge('#${product.id}'),
              _buildMiniBadge('${product.weight.toStringAsFixed(2)} gr'),
            ],
          ),
          const SizedBox(height: 14),
          _buildInfoRow('Stok', product.stockQuantity.toString()),
          _buildInfoRow('Alis', _formatCurrency(product.purchasePrice)),
          _buildInfoRow('Satis', _formatCurrency(product.salePrice)),
          _buildInfoRow(
            'Onerilen',
            product.currentPricing == null
                ? '-'
                : _formatCurrency(product.currentPricing!.recommendedSalePrice),
            emphasize: product.currentPricing != null,
          ),
          if (_canWrite) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildCardActionButton(
                    label: 'Duzenle',
                    icon: Icons.edit_outlined,
                    onPressed: _loading ? null : () => _editProduct(product),
                  ),
                ),
                if (_canDelete) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildCardActionButton(
                      label: 'Sil',
                      icon: Icons.delete_outline,
                      onPressed: _loading
                          ? null
                          : () => _deleteProduct(product),
                      destructive: true,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool emphasize = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: _textMuted,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: emphasize ? _goldSoft : _textMain,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _textMuted,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 460),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: _panelColor.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: _gold.withValues(alpha: 0.12)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: _gold,
                size: 34,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Liste henuz bos',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'Bu ekrandan yetkili oturumla yeni urun ekleyebilir veya mevcut API kayitlarini yenileyebilirsin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _textMuted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  DataRow _buildProductRow(Product product) {
    return DataRow(
      cells: [
        DataCell(Text('#${product.id}')),
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 180, maxWidth: 240),
            child: Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
        DataCell(_buildTypeBadge(product.type)),
        DataCell(Text('${product.weight.toStringAsFixed(2)} gr')),
        DataCell(Text(product.stockQuantity.toString())),
        DataCell(Text(_formatCurrency(product.purchasePrice))),
        DataCell(Text(_formatCurrency(product.salePrice))),
        DataCell(
          Text(
            product.currentPricing == null
                ? '-'
                : _formatCurrency(product.currentPricing!.recommendedSalePrice),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _gold.withValues(alpha: 0.08)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTableActionButton(
                  icon: Icons.edit_outlined,
                  tooltip: 'Duzenle',
                  onPressed: _canWrite && !_loading
                      ? () => _editProduct(product)
                      : null,
                ),
                if (_canDelete) ...[
                  const SizedBox(width: 8),
                  _buildTableActionButton(
                    icon: Icons.delete_outline,
                    tooltip: 'Sil',
                    onPressed: !_loading ? () => _deleteProduct(product) : null,
                    destructive: true,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCardActionButton({
    required String label,
    required IconData icon,
    required VoidCallback? onPressed,
    bool destructive = false,
  }) {
    final borderColor = destructive
        ? const Color(0xFFEF9A9A).withValues(alpha: 0.45)
        : _gold.withValues(alpha: 0.22);
    final foregroundColor = destructive ? const Color(0xFFFFD7D7) : _textMain;

    return SizedBox(
      height: 46,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: foregroundColor,
          side: BorderSide(color: borderColor),
          backgroundColor: Colors.white.withValues(alpha: 0.04),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        icon: Icon(icon, size: 18),
        label: Text(label),
      ),
    );
  }

  Widget _buildTableActionButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    bool destructive = false,
  }) {
    final foregroundColor = destructive ? const Color(0xFFFFB3B3) : _goldSoft;
    final backgroundColor = destructive
        ? const Color(0xFFFF6B6B).withValues(alpha: 0.12)
        : _gold.withValues(alpha: 0.10);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 18, color: foregroundColor),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeBadge(ProductType type) {
    final colors = _typeColors(type);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: colors.$1.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.$1.withValues(alpha: 0.22)),
      ),
      child: Text(
        _typeLabel(type),
        style: TextStyle(color: colors.$2, fontWeight: FontWeight.w600),
      ),
    );
  }

  String _formatCurrency(double value, {bool compact = false}) {
    final fixed = compact ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final whole = parts.first;
    final decimals = parts.length > 1 ? parts[1] : null;
    final reversed = whole.split('').reversed.toList();
    final groups = <String>[];

    for (var i = 0; i < reversed.length; i += 3) {
      groups.add(
        reversed
            .sublist(i, i + 3 > reversed.length ? reversed.length : i + 3)
            .reversed
            .join(),
      );
    }

    final formattedWhole = groups.reversed.join('.');

    if (compact) {
      return '$formattedWhole ₺';
    }

    return '$formattedWhole,${decimals ?? '00'} ₺';
  }

  String _typeLabel(ProductType type) {
    switch (type) {
      case ProductType.gold:
        return 'Altin';
      case ProductType.silver:
        return 'Gumus';
      case ProductType.diamond:
        return 'Pirlanta';
    }
  }

  (Color, Color) _typeColors(ProductType type) {
    switch (type) {
      case ProductType.gold:
        return (_gold, _goldSoft);
      case ProductType.silver:
        return (_silver, _silverSoft);
      case ProductType.diamond:
        return (_diamond, _diamondSoft);
    }
  }
}
