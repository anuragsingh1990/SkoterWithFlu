/// A generic API response wrapper matching your backend JSON structure:
/// {
///   "success": true,
///   "message": "...",
///   "data": { ... },
///   "statusCode": 0,
///   "totalItems": 0
/// }
class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final int? statusCode;
  final int? totalItems;

  const ApiResponse({
    this.success = false,
    this.message,
    this.data,
    this.statusCode,
    this.totalItems,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json) fromJsonT,
  ) {
    final rawData = json['data'] ?? json['result'];

    return ApiResponse<T>(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String?,
      data: rawData != null ? fromJsonT(rawData) : null,
      statusCode: (json['statusCode'] as num?)?.toInt(),
      totalItems: (json['totalItems'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson(Object? Function(T? value) toJsonT) => {
        'success': success,
        'message': message,
        'data': data != null ? toJsonT(data) : null,
        'statusCode': statusCode,
        'totalItems': totalItems,
      };
}
