class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors = const [],
  });

  final bool success;
  final String message;
  final T? data;
  final List<String> errors;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? value) fromData,
  ) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? json['Success'] as bool? ?? false,
      message: json['message'] as String? ?? json['Message'] as String? ?? '',
      data: json.containsKey('data') || json.containsKey('Data')
          ? fromData(json['data'] ?? json['Data'])
          : null,
      errors: ((json['errors'] ?? json['Errors']) as List<dynamic>? ?? const [])
          .map((item) => item.toString())
          .toList(),
    );
  }
}
