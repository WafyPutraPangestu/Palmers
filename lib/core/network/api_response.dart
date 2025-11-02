import 'package:equatable/equatable.dart';

class ApiResponse<T> extends Equatable {
  final bool success;
  final String message;
  final T? data;
  final Map<String, dynamic>? errors;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.errors,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'],
      errors: json['errors'],
    );
  }

  @override
  List<Object?> get props => [success, message, data, errors];
}

class PaginationMeta extends Equatable {
  final bool hasNextPage;
  final int? nextCursor;
  final int perPage;
  final int? currentCursor;

  const PaginationMeta({
    required this.hasNextPage,
    this.nextCursor,
    required this.perPage,
    this.currentCursor,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      hasNextPage: json['has_next_page'] ?? false,
      nextCursor: _parseIntSafely(json['next_cursor']),
      perPage: _parseIntSafely(json['per_page']) ?? 15,
      currentCursor: _parseIntSafely(json['current_cursor']),
    );
  }

  static int? _parseIntSafely(dynamic value) {
    if (value == null) return null;

    if (value is int) return value;

    if (value is String) {
      return int.tryParse(value);
    }

    if (value is double) return value.toInt();

    return null;
  }

  @override
  List<Object?> get props => [hasNextPage, nextCursor, perPage, currentCursor];
}

class PaginatedApiResponse<T> extends Equatable {
  final bool success;
  final String message;
  final List<T> data;
  final PaginationMeta pagination;
  final dynamic filters;

  const PaginatedApiResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.pagination,
    this.filters,
  });

  factory PaginatedApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    final dataList = json['data'] as List? ?? [];

    return PaginatedApiResponse<T>(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: dataList
          .map((item) => fromJsonT(item as Map<String, dynamic>))
          .toList(),
      pagination: PaginationMeta.fromJson(json['pagination'] ?? {}),
      filters: json['filters'],
    );
  }

  @override
  List<Object?> get props => [success, message, data, pagination, filters];
}

abstract class ResourceState<T> extends Equatable {
  const ResourceState();
}

class InitialState<T> extends ResourceState<T> {
  const InitialState();

  @override
  List<Object?> get props => [];
}

class LoadingState<T> extends ResourceState<T> {
  const LoadingState();

  @override
  List<Object?> get props => [];
}

class LoadedState<T> extends ResourceState<T> {
  final List<T> data;
  final bool hasMore;
  final bool isLoadingMore;

  const LoadedState({
    required this.data,
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  LoadedState<T> copyWith({List<T>? data, bool? hasMore, bool? isLoadingMore}) {
    return LoadedState<T>(
      data: data ?? this.data,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [data, hasMore, isLoadingMore];
}

class ErrorState<T> extends ResourceState<T> {
  final String message;
  final List<T>? existingData;

  const ErrorState(this.message, {this.existingData});

  @override
  List<Object?> get props => [message, existingData];
}
