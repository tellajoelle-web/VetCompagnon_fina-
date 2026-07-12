/// Provider de gestion des hospitalisations.
///
/// Gère :
/// - Liste des hospitalisations actives (plan des cages)
/// - Détail d'une hospitalisation (avec logs cliniques)
/// - Admission, logs, discharge, bill
/// - Mes hospitalisations (CLIENT)
library;

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/utils/result.dart';
import '../data/models/accounting_model.dart';
import '../data/models/hospitalization_model.dart';
import '../data/repositories/hospitalization_repository.dart';

enum ViewState { initial, loading, success, error }

/// Provider de gestion des hospitalisations.
class HospitalizationProvider extends ChangeNotifier {
  final HospitalizationRepository _repository;

  HospitalizationProvider({required HospitalizationRepository repository})
      : _repository = repository;

  // =========================================================================
  // État — Liste
  // =========================================================================

  ViewState _listState = ViewState.initial;
  ViewState get listState => _listState;

  List<HospitalizationModel> _hospitalizations = [];
  List<HospitalizationModel> get hospitalizations => _hospitalizations;

  Failure? _listFailure;
  Failure? get listFailure => _listFailure;

  // =========================================================================
  // État — Détail
  // =========================================================================

  ViewState _detailState = ViewState.initial;
  ViewState get detailState => _detailState;

  HospitalizationModel? _currentHospitalization;
  HospitalizationModel? get currentHospitalization => _currentHospitalization;

  Failure? _detailFailure;
  Failure? get detailFailure => _detailFailure;

  // =========================================================================
  // État — Actions
  // =========================================================================

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  Failure? _actionFailure;
  Failure? get actionFailure => _actionFailure;

  // =========================================================================
  // Liste — VET/SUPERVISOR/SELLER
  // =========================================================================

  Future<void> loadHospitalizations({String? status}) async {
    _listState = ViewState.loading;
    _listFailure = null;
    notifyListeners();

    final result = await _repository.listHospitalizations(status: status);

    await result.fold(
      onSuccess: (list) {
        _hospitalizations = list;
        _listState = ViewState.success;
      },
      onError: (failure) {
        _listFailure = failure;
        _listState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Liste — CLIENT (mes hospitalisations)
  // =========================================================================

  Future<void> loadMyHospitalizations() async {
    _listState = ViewState.loading;
    _listFailure = null;
    notifyListeners();

    final result = await _repository.listMyHospitalizations();

    await result.fold(
      onSuccess: (list) {
        _hospitalizations = list;
        _listState = ViewState.success;
      },
      onError: (failure) {
        _listFailure = failure;
        _listState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Détail — VET/SUPERVISOR/SELLER
  // =========================================================================

  Future<void> loadHospitalizationDetail(String id) async {
    _detailState = ViewState.loading;
    _detailFailure = null;
    notifyListeners();

    final result = await _repository.getHospitalization(id);

    await result.fold(
      onSuccess: (hospitalization) {
        _currentHospitalization = hospitalization;
        _detailState = ViewState.success;
      },
      onError: (failure) {
        _detailFailure = failure;
        _detailState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Détail — CLIENT (sécurisé)
  // =========================================================================

  Future<void> loadMyHospitalizationDetail(String id) async {
    _detailState = ViewState.loading;
    _detailFailure = null;
    notifyListeners();

    final result = await _repository.getMyHospitalization(id);

    await result.fold(
      onSuccess: (hospitalization) {
        _currentHospitalization = hospitalization;
        _detailState = ViewState.success;
      },
      onError: (failure) {
        _detailFailure = failure;
        _detailState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Admission (VET/SUPERVISOR)
  // =========================================================================

  Future<HospitalizationModel?> admitAnimal({
    required String appointmentId,
    required HospitalizationAdmissionData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    HospitalizationModel? result_hospitalization;
    final result = await _repository.admitAnimal(
      appointmentId: appointmentId,
      data: data,
    );

    await result.fold(
      onSuccess: (hospitalization) {
        result_hospitalization = hospitalization;
        _hospitalizations = [hospitalization, ..._hospitalizations];
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return result_hospitalization;
  }

  // =========================================================================
  // Log clinique (VET/SUPERVISOR/SELLER)
  // =========================================================================

  Future<bool> recordLog({
    required String hospitalizationId,
    required HospitalizationLogData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.recordLog(
      hospitalizationId: hospitalizationId,
      data: data,
    );

    bool success = false;
    await result.fold(
      onSuccess: (log) {
        // Recharge le détail pour avoir la liste complète à jour
        loadHospitalizationDetail(hospitalizationId);
        success = true;
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  // =========================================================================
  // Sortie clinique (VET/SUPERVISOR)
  // =========================================================================

  Future<bool> discharge({
    required String id,
    required HospitalizationDischargeData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.discharge(id: id, data: data);

    bool success = false;
    await result.fold(
      onSuccess: (hospitalization) {
        // Met à jour dans la liste
        final index = _hospitalizations.indexWhere((h) => h.id == id);
        if (index != -1) {
          _hospitalizations[index] = hospitalization;
        }
        _currentHospitalization = hospitalization;
        success = true;
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  // =========================================================================
  // Facturation (VET/SUPERVISOR)
  // =========================================================================

  Future<AccountingDocumentModel?> billHospitalization({
    required String id,
    required HospitalizationBillData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    AccountingDocumentModel? invoice;
    final result = await _repository.billHospitalization(id: id, data: data);

    await result.fold(
      onSuccess: (doc) {
        invoice = doc;
        // Met à jour le statut dans la liste
        final index = _hospitalizations.indexWhere((h) => h.id == id);
        if (index != -1) {
          _hospitalizations[index] = _hospitalizations[index].copyWith(
            isBilled: true,
          );
        }
        if (_currentHospitalization?.id == id) {
          _currentHospitalization = _currentHospitalization!.copyWith(
            isBilled: true,
          );
        }
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return invoice;
  }

  // =========================================================================
  // Helpers
  // =========================================================================

  void clearCurrentHospitalization() {
    _currentHospitalization = null;
    _detailState = ViewState.initial;
    _detailFailure = null;
    notifyListeners();
  }

  void clearActionFailure() {
    _actionFailure = null;
    notifyListeners();
  }
}