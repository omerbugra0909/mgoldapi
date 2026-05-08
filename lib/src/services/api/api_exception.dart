class ApiException implements Exception {
  const ApiException(this.message, {this.errors = const [], this.statusCode});

  final String message;
  final List<String> errors;
  final int? statusCode;

  @override
  String toString() => message;
}
