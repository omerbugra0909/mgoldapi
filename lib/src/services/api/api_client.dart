import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../config/app_config.dart';
import '../../models/api_response.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({
    required this.config,
    required this.tokenStorage,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final AppConfig config;
  final TokenStorage tokenStorage;
  final http.Client _httpClient;

  void close() {
    _httpClient.close();
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final base = Uri.parse(config.baseUrl);
    final normalizedBasePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    final normalizedRequestPath = path.startsWith('/') ? path : '/$path';
    final requestPath =
        normalizedBasePath.endsWith('/api') &&
            normalizedRequestPath.startsWith('/api/')
        ? normalizedRequestPath.substring('/api'.length)
        : normalizedRequestPath;

    return base.replace(
      path: '$normalizedBasePath$requestPath',
      queryParameters: queryParameters == null || queryParameters.isEmpty
          ? null
          : queryParameters,
    );
  }

  Future<T> get<T>(
    String path,
    T Function(Object? json) fromData, {
    Map<String, String>? queryParameters,
    bool authorized = true,
  }) async {
    return _send(
      () async => _httpClient.get(
        _uri(path, queryParameters),
        headers: await _headers(authorized: authorized),
      ),
      fromData,
    );
  }

  Future<T> post<T>(
    String path,
    Object? body,
    T Function(Object? json) fromData, {
    bool authorized = true,
  }) async {
    return _send(
      () async => _httpClient.post(
        _uri(path),
        headers: await _headers(authorized: authorized),
        body: jsonEncode(body),
      ),
      fromData,
    );
  }

  Future<T> put<T>(
    String path,
    Object? body,
    T Function(Object? json) fromData, {
    bool authorized = true,
  }) async {
    return _send(
      () async => _httpClient.put(
        _uri(path),
        headers: await _headers(authorized: authorized),
        body: jsonEncode(body),
      ),
      fromData,
    );
  }

  Future<T> delete<T>(
    String path,
    T Function(Object? json) fromData, {
    bool authorized = true,
  }) async {
    return _send(
      () async => _httpClient.delete(
        _uri(path),
        headers: await _headers(authorized: authorized),
      ),
      fromData,
    );
  }

  Future<int> probe() async {
    try {
      final response = await _httpClient
          .get(
            _uri('/api/health'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(Duration(seconds: config.requestTimeoutSeconds));
      return response.statusCode;
    } on TimeoutException {
      throw const ApiException('API sunucusuna erisim zaman asimina ugradi.');
    } on SocketException {
      throw ApiException(
        'API sunucusuna baglanilamadi. Base URL: ${config.baseUrl}',
      );
    } on http.ClientException catch (error) {
      throw ApiException(error.message);
    }
  }

  Future<Map<String, String>> _headers({required bool authorized}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (authorized) {
      final session = await tokenStorage.readSession();
      if (session?.token case final token? when token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<T> _send<T>(
    Future<http.Response> Function() request,
    T Function(Object? json) fromData,
  ) async {
    late final http.Response response;

    try {
      response = await request().timeout(
        Duration(seconds: config.requestTimeoutSeconds),
      );
    } on TimeoutException {
      throw const ApiException('Request timed out.');
    } on SocketException {
      throw ApiException(
        'API sunucusuna baglanilamadi. Base URL: ${config.baseUrl}',
      );
    } on http.ClientException catch (error) {
      throw ApiException(error.message);
    }

    final Object? payload;
    try {
      payload = response.body.isEmpty ? null : jsonDecode(response.body);
    } on FormatException {
      throw ApiException(
        response.statusCode < 200 || response.statusCode >= 300
            ? 'API yaniti okunamadi. HTTP durum kodu: ${response.statusCode}.'
            : 'API beklenen JSON formatinda yanit vermedi.',
        statusCode: response.statusCode,
      );
    }

    if (payload is! Map<String, dynamic>) {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const ApiException('Request failed.');
      }

      return fromData(payload);
    }

    final hasEnvelopeKeys =
        payload.containsKey('success') ||
        payload.containsKey('Success') ||
        payload.containsKey('data') ||
        payload.containsKey('Data') ||
        payload.containsKey('message') ||
        payload.containsKey('Message') ||
        payload.containsKey('errors') ||
        payload.containsKey('Errors');

    if (!hasEnvelopeKeys) {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw const ApiException('Request failed.');
      }

      return fromData(payload);
    }

    final envelope = ApiResponse<T>.fromJson(payload, fromData);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        !envelope.success) {
      throw ApiException(
        envelope.message.isEmpty ? 'Request failed.' : envelope.message,
        errors: envelope.errors,
        statusCode: response.statusCode,
      );
    }

    final data = envelope.data;
    if (data == null) {
      throw const ApiException('Response data was empty.');
    }

    return data;
  }
}
