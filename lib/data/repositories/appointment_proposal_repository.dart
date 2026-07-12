/// Repository de gestion des propositions de rendez-vous.
library;

import 'package:dio/dio.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/appointment_model.dart';
import '../models/appointment_proposal_model.dart';

/// Repository de gestion des propositions de rendez-vous.
class AppointmentProposalRepository {
  final ApiClient _apiClient;

  AppointmentProposalRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  /// Soumet une proposition de RDV (CLIENT).
  Future<Result<AppointmentProposalModel>> submitProposal(
      ProposalFormData data,
      ) async {
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        '/appointment-proposals',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      final proposalData =
          responseData['proposal'] as Map<String, dynamic>? ?? {};
      return Result.success(AppointmentProposalModel.fromJson(proposalData));
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Liste les propositions reçues (VET/SUPERVISOR).
  Future<Result<List<AppointmentProposalModel>>> listProposals({
    String? status,
  }) async {
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        '/clinic/appointment-proposals',
        queryParameters: status != null ? {'status': status} : null,
      );

      final data = response.data?['data'] as Map<String, dynamic>? ?? {};
      final proposals = (data['proposals'] as List<dynamic>?)
          ?.map(
            (e) => AppointmentProposalModel.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList() ??
          [];

      return Result.success(proposals);
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  /// Répond à une proposition (VET/SUPERVISOR).
  ///
  /// Si [action] = 'ACCEPT', retourne le RDV créé.
  /// Si [action] = 'RESCHEDULE', retourne la proposition mise à jour.
  Future<Result<ProposalResponseResult>> respondToProposal({
    required String proposalId,
    required ProposalResponseData data,
  }) async {
    try {
      final response = await _apiClient.patch<Map<String, dynamic>>(
        '/clinic/appointment-proposals/$proposalId/respond',
        data: data.toJson(),
      );

      final responseData = response.data?['data'] as Map<String, dynamic>? ?? {};
      return Result.success(
        ProposalResponseResult.fromJson(responseData, data.action),
      );
    } on DioException catch (e) {
      return Result.error(_mapDioError(e));
    } catch (e) {
      return Result.error(_mapGenericError(e));
    }
  }

  // =========================================================================
  // 🛠️ Helpers
  // =========================================================================

  Failure _mapDioError(DioException e) {
    final error = e.error;
    if (error is ValidationException) {
      return ValidationFailure(message: error.message, errors: error.errors);
    }
    if (error is NotFoundException) return const NotFoundFailure();
    if (error is ForbiddenException) return const ForbiddenFailure();
    if (error is ServerException) {
      return ServerFailure(message: error.message, statusCode: error.statusCode);
    }
    return ServerFailure(message: e.message ?? 'Erreur inconnue');
  }

  Failure _mapGenericError(Object e) => ServerFailure(message: e.toString());
}

/// Résultat de la réponse à une proposition.
class ProposalResponseResult {
  final String action; // ACCEPT ou RESCHEDULE
  final AppointmentModel? appointment; // Si ACCEPT
  final AppointmentProposalModel? proposal; // Si RESCHEDULE

  const ProposalResponseResult({
    required this.action,
    this.appointment,
    this.proposal,
  });

  factory ProposalResponseResult.fromJson(
      Map<String, dynamic> json,
      String action,
      ) {
    if (action == 'ACCEPT') {
      final appointmentData =
      json['appointment'] as Map<String, dynamic>?;
      return ProposalResponseResult(
        action: action,
        appointment:
        appointmentData != null ? AppointmentModel.fromJson(appointmentData) : null,
      );
    } else {
      final proposalData = json['proposal'] as Map<String, dynamic>?;
      return ProposalResponseResult(
        action: action,
        proposal:
        proposalData != null ? AppointmentProposalModel.fromJson(proposalData) : null,
      );
    }
  }
}