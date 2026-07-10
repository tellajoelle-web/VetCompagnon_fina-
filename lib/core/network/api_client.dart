import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'auth_interceptor.dart';
import 'logging_interceptor.dart';
import 'error_interceptor.dart';
import 'package:vetcompagnon/core/storage/secure_storage_service.dart';

class ApiClient {
  final SecureStorageService _storage;
  late Dio _dio;

  ApiClient(this._storage);

  Dio get dio => _dio;

  void init({Future<void> Function()? onLogout}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        sendTimeout: AppConfig.sendTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      AuthInterceptor(_storage, onLogout: onLogout),
      LoggingInterceptor(),
      ErrorInterceptor(),
    ]);
  }
}
