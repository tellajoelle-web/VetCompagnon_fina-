/// Interceptor de logging pour Dio.
///
/// Utilise `pretty_dio_logger` pour afficher les requêtes/réponses
/// de manière lisible en mode debug.
library;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

/// Interceptor de logging pour le débogage.
class LoggingInterceptor extends Interceptor {
  final PrettyDioLogger _logger;

  LoggingInterceptor()
      : _logger = PrettyDioLogger(
    requestHeader: kDebugMode,
    requestBody: kDebugMode,
    responseBody: kDebugMode,
    responseHeader: false,
    error: kDebugMode,
    request: kDebugMode,
    logPrint: (object) => debugPrint(object.toString()),
  );

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      _logger.onRequest(options, handler);
    } else {
      handler.next(options);
    }
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      _logger.onResponse(response, handler);
    } else {
      handler.next(response);
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      _logger.onError(err, handler);
    } else {
      handler.next(err);
    }
  }
}