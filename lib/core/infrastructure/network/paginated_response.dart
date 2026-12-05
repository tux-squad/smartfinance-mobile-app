/// Spring Data `Page<T>` response model shared across paginated API endpoints.
class PaginatedResponse<T> {
  const PaginatedResponse({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.isFirst,
    required this.isLast,
  });

  final List<T> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool isFirst;
  final bool isLast;

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> item) fromJsonT,
  ) {
    final rawContent = json['content'] as List<dynamic>? ?? const [];
    return PaginatedResponse<T>(
      content: rawContent
          .whereType<Map<String, dynamic>>()
          .map(fromJsonT)
          .toList(),
      pageNumber: json['number'] as int? ?? 0,
      pageSize: json['size'] as int? ?? 10,
      totalElements: json['totalElements'] as int? ?? 0,
      totalPages: json['totalPages'] as int? ?? 0,
      isFirst: json['first'] as bool? ?? true,
      isLast: json['last'] as bool? ?? true,
    );
  }
}
