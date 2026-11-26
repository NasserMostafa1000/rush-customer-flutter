/// Generic envelope for typical REST API payloads.
///
/// Adjust field names when a real backend contract is known.
class ApiResponse<T> {
  const ApiResponse({
    required this.success,
    this.message,
    this.data,
    this.statusCode,
  });

  final bool success;
  final String? message;
  final T? data;
  final int? statusCode;

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, {
    T Function(Object? json)? fromJsonT,
    int? statusCode,
  }) {
    return ApiResponse<T>(
      success: json['success'] as bool? ?? true,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : fromJsonT != null
              ? fromJsonT(json['data'])
              : json['data'] as T?,
      statusCode: statusCode,
    );
  }

  Map<String, dynamic> toJson(Object? Function(T value)? toJsonT) {
    return {
      'success': success,
      'message': message,
      'data': data == null
          ? null
          : toJsonT != null
              ? toJsonT(data as T)
              : data,
    };
  }
}

/// Paginated list wrapper.
class PaginatedResponse<T> {
  const PaginatedResponse({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.hasMore,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;
  final bool hasMore;

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json, {
    required T Function(Map<String, dynamic> json) fromJsonT,
  }) {
    final rawItems = json['items'] as List<dynamic>? ??
        json['data'] as List<dynamic>? ??
        const [];

    final page = json['page'] as int? ?? 1;
    final pageSize = json['page_size'] as int? ?? rawItems.length;
    final total = json['total'] as int? ?? rawItems.length;

    return PaginatedResponse<T>(
      items: rawItems
          .whereType<Map<String, dynamic>>()
          .map(fromJsonT)
          .toList(),
      page: page,
      pageSize: pageSize,
      total: total,
      hasMore: page * pageSize < total,
    );
  }
}
