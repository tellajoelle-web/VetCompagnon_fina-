import 'package:dio/dio.dart';

import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/accounting_model.dart';

class AccountingRepository {
  final Dio _dio;
  AccountingRepository(this._dio);

  String _url(String e) => '${AppConfig.baseUrl}${AppConfig.apiPrefix}$e';
  String _id(String e, String id) => e.replaceAll('{id}', id);

  String _msg(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) return data['message'];
    return e.message ?? fallback;
  }

  /// GET /accounting/dashboard
  Future<Result<Map<String, dynamic>>> getDashboard({String? from, String? to}) async {
    try {
      final qp = <String, dynamic>{};
      if (from != null) qp['from'] = from;
      if (to != null) qp['to'] = to;
      final res = await _dio.get(_url(ApiEndpoints.accountingDashboard), queryParameters: qp.isNotEmpty ? qp : null);
      return Result.success(res.data['data'] is Map ? Map<String, dynamic>.from(res.data['data']) : {});
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// GET /accounting/documents?type=&status=
  Future<Result<List<AccountingDocument>>> getDocuments({String? type, String? status}) async {
    try {
      final qp = <String, dynamic>{};
      if (type != null) qp['type'] = type;
      if (status != null) qp['status'] = status;
      final res = await _dio.get(_url(ApiEndpoints.documents), queryParameters: qp.isNotEmpty ? qp : null);
      final data = res.data['data'];
      final list = data is Map ? (data['data'] as List? ?? data['documents'] ?? []) : (data as List? ?? []);
      return Result.success(list.map((e) => AccountingDocument.fromJson(e as Map<String, dynamic>)).toList());
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// GET /accounting/documents/{id}
  Future<Result<AccountingDocument>> getDocument(String id) async {
    try {
      final res = await _dio.get(_url(_id(ApiEndpoints.documentDetail, id)));
      final data = res.data['data'];
      final doc = data is Map ? data['document'] ?? data : data;
      return Result.success(AccountingDocument.fromJson(doc as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// POST /accounting/documents
  Future<Result<AccountingDocument>> createDocument(Map<String, dynamic> body) async {
    try {
      final res = await _dio.post(_url(ApiEndpoints.createDocument), data: body);
      final data = res.data['data'];
      final doc = data is Map ? data['document'] ?? data : data;
      return Result.success(AccountingDocument.fromJson(doc as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur création'), e.response?.statusCode);
    }
  }

  /// PATCH /accounting/documents/{id}/validate
  Future<Result<void>> validateDocument(String id) async {
    try {
      await _dio.patch(_url(_id(ApiEndpoints.validateDocument, id)));
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur validation'), e.response?.statusCode);
    }
  }

  /// PATCH /accounting/documents/{id}/cancel
  Future<Result<void>> cancelDocument(String id, String reason) async {
    try {
      await _dio.patch(_url(_id(ApiEndpoints.cancelDocument, id)), data: {'cancel_reason': reason});
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// POST /accounting/documents/{id}/payments
  Future<Result<Map<String, dynamic>>> recordPayment(String id, {required double amount, required String paymentMethod, String? reference}) async {
    try {
      final res = await _dio.post(_url(_id(ApiEndpoints.recordPayment, id)), data: {
        'amount': amount,
        'payment_method': paymentMethod,
        if (reference != null) 'reference': reference,
      });
      return Result.success(res.data['data'] is Map ? Map<String, dynamic>.from(res.data['data']) : {});
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur paiement'), e.response?.statusCode);
    }
  }

  /// POST /accounting/documents/{id}/convert-to-invoice
  Future<Result<Map<String, dynamic>>> convertToInvoice(String id) async {
    try {
      final res = await _dio.post(_url(_id(ApiEndpoints.convertToInvoice, id)));
      return Result.success(res.data['data'] is Map ? Map<String, dynamic>.from(res.data['data']) : {});
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur conversion'), e.response?.statusCode);
    }
  }

  /// GET /clinic/expenses
  Future<Result<List<ClinicExpense>>> getExpenses({String? status}) async {
    try {
      final qp = <String, dynamic>{};
      if (status != null) qp['status'] = status;
      final res = await _dio.get(_url(ApiEndpoints.expenses), queryParameters: qp.isNotEmpty ? qp : null);
      final data = res.data['data'];
      final list = data is Map ? (data['data'] as List? ?? []) : (data as List? ?? []);
      return Result.success(list.map((e) => ClinicExpense.fromJson(e as Map<String, dynamic>)).toList());
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur'), e.response?.statusCode);
    }
  }

  /// POST /clinic/expenses
  Future<Result<ClinicExpense>> createExpense(Map<String, dynamic> body) async {
    try {
      final res = await _dio.post(_url(ApiEndpoints.createExpense), data: body);
      final data = res.data['data'];
      final exp = data is Map ? data['expense'] ?? data : data;
      return Result.success(ClinicExpense.fromJson(exp as Map<String, dynamic>));
    } on DioException catch (e) {
      return Result.failure(_msg(e, 'Erreur création dépense'), e.response?.statusCode);
    }
  }
}
