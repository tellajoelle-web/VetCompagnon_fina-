/// Modèle générique pour les réponses API paginées.
///
/// Toutes les réponses API suivent le format :
/// `{ status, message, data }` ou `{ status, message, errors }`.
library;

import 'package:equatable/equatable.dart';

/// Réponse API générique typée.
class ApiResponse<T> extends Equatable {
  final int status;
  final String message;
  final T? data;
  final Map<String, List<String>>? errors;
  final String? missing;

  const ApiResponse({
    required this.status,
    required this.message,
    this.data,
    this.errors,
    this.missing,
  });

  @override
  List<Object?> get props => [status, message, data, errors, missing];
}

/// Métadonnées de pagination.
class PaginationMeta extends Equatable {
  final int total;
  final int perPage;
  final int currentPage;
  final int lastPage;
  final String? nextPageUrl;
  final String? prevPageUrl;

  const PaginationMeta({
    required this.total,
    required this.perPage,
    required this.currentPage,
    required this.lastPage,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      total: json['total'] as int? ?? 0,
      perPage: json['per_page'] as int? ?? 20,
      currentPage: json['current_page'] as int? ?? 1,
      lastPage: json['last_page'] as int? ?? 1,
      nextPageUrl: json['next_page_url'] as String?,
      prevPageUrl: json['prev_page_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'per_page': perPage,
      'current_page': currentPage,
      'last_page': lastPage,
      if (nextPageUrl != null) 'next_page_url': nextPageUrl,
      if (prevPageUrl != null) 'prev_page_url': prevPageUrl,
    };
  }

  bool get hasMore => currentPage < lastPage;

  @override
  List<Object?> get props =>
      [total, perPage, currentPage, lastPage, nextPageUrl, prevPageUrl];
}

/// Réponse API paginée.
class PaginatedResponse<T> extends Equatable {
  final int status;
  final String message;
  final List<T> data;
  final PaginationMeta pagination;

  const PaginatedResponse({
    required this.status,
    required this.message,
    required this.data,
    required this.pagination,
  });

  @override
  List<Object?> get props => [status, message, data, pagination];
}