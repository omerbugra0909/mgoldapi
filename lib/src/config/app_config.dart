import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig({required this.baseUrl, this.requestTimeoutSeconds = 20});

  static const apiBaseUrlEnvironmentKey = 'MGOLD_API_BASE_URL';

  final String baseUrl;
  final int requestTimeoutSeconds;

  factory AppConfig.fromEnvironment({String? persistedBaseUrl}) {
    const environmentBaseUrl = String.fromEnvironment(
      apiBaseUrlEnvironmentKey,
      defaultValue: '',
    );

    final resolvedBaseUrl = _firstNonEmpty([
      environmentBaseUrl,
      persistedBaseUrl,
      _defaultBaseUrl(),
    ]);

    return AppConfig(baseUrl: _normalizeBaseUrl(resolvedBaseUrl));
  }

  AppConfig copyWith({String? baseUrl, int? requestTimeoutSeconds}) {
    return AppConfig(
      baseUrl: baseUrl == null ? this.baseUrl : _normalizeBaseUrl(baseUrl),
      requestTimeoutSeconds:
          requestTimeoutSeconds ?? this.requestTimeoutSeconds,
    );
  }

  static String _defaultBaseUrl() {
    if (kIsWeb) {
      return kReleaseMode ? Uri.base.origin : 'http://127.0.0.1:5139';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5139';
    }

    return 'http://127.0.0.1:5139';
  }

  static String _normalizeBaseUrl(String value) {
    final normalized = value.trim();
    return normalized.endsWith('/')
        ? normalized.substring(0, normalized.length - 1)
        : normalized;
  }

  static String _firstNonEmpty(Iterable<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    return _defaultBaseUrl();
  }

  static List<String> recommendedBaseUrls() {
    if (kIsWeb) {
      return kReleaseMode
          ? [Uri.base.origin]
          : const ['http://127.0.0.1:5139', 'http://localhost:5139'];
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return const ['http://10.0.2.2:5139', 'http://127.0.0.1:5139'];
    }

    return const ['http://127.0.0.1:5139'];
  }
}
