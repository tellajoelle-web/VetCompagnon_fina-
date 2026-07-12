/// Provider de gestion des dossiers médicaux et actes médicaux.
///
/// Gère :
/// - Dossier médical d'un animal (historique complet)
/// - Consultations directes (create/detail/treatments)
/// - Rapports d'actes médicaux (9 types)
/// - Prescriptions et délivrance
/// - Pièces jointes médicales
library;

import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/utils/result.dart';
import '../data/models/medical_record_model.dart';
import '../data/repositories/medical_repository.dart';

enum ViewState { initial, loading, success, error }

/// Provider de gestion des dossiers médicaux.
class MedicalProvider extends ChangeNotifier {
  final MedicalRepository _repository;

  MedicalProvider({required MedicalRepository repository})
      : _repository = repository;

  // =========================================================================
  // État — Dossier médical
  // =========================================================================

  ViewState _recordState = ViewState.initial;
  ViewState get recordState => _recordState;

  MedicalRecordModel? _medicalRecord;
  MedicalRecordModel? get medicalRecord => _medicalRecord;

  Failure? _recordFailure;
  Failure? get recordFailure => _recordFailure;

  // =========================================================================
  // État — Consultation
  // =========================================================================

  ViewState _consultationState = ViewState.initial;
  ViewState get consultationState => _consultationState;

  MedicalActModel? _currentConsultation;
  MedicalActModel? get currentConsultation => _currentConsultation;

  Failure? _consultationFailure;
  Failure? get consultationFailure => _consultationFailure;

  // =========================================================================
  // État — Actions
  // =========================================================================

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  Failure? _actionFailure;
  Failure? get actionFailure => _actionFailure;

  // =========================================================================
  // Dossier médical d'un animal
  // =========================================================================

  Future<void> loadMedicalRecords(String animalId) async {
    _recordState = ViewState.loading;
    _recordFailure = null;
    notifyListeners();

    final result = await _repository.getMedicalRecords(animalId);

    await result.fold(
      onSuccess: (record) {
        _medicalRecord = record;
        _recordState = ViewState.success;
      },
      onError: (failure) {
        _recordFailure = failure;
        _recordState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Consultation directe (create)
  // =========================================================================

  Future<MedicalActModel?> createConsultation(
      ConsultationFormData data,
      ) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    MedicalActModel? createdConsultation;
    final result = await _repository.createConsultation(data);

    await result.fold(
      onSuccess: (consultation) {
        createdConsultation = consultation;
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return createdConsultation;
  }

  // =========================================================================
  // Détail d'une consultation
  // =========================================================================

  Future<void> loadConsultationDetail(String id) async {
    _consultationState = ViewState.loading;
    _consultationFailure = null;
    notifyListeners();

    final result = await _repository.getConsultation(id);

    await result.fold(
      onSuccess: (consultation) {
        _currentConsultation = consultation;
        _consultationState = ViewState.success;
      },
      onError: (failure) {
        _consultationFailure = failure;
        _consultationState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Ajouter des traitements
  // =========================================================================

  Future<bool> addTreatments({
    required String consultationId,
    required List<TreatmentFormData> treatments,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.addTreatments(
      consultationId: consultationId,
      treatments: treatments,
    );

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        // Recharge la consultation pour avoir les traitements à jour
        loadConsultationDetail(consultationId);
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
  // Rapport d'acte médical (agenda)
  // =========================================================================

  Future<MedicalActCompletionResponse?> submitMedicalActReport({
    required String actId,
    required MedicalActReportFormData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    MedicalActCompletionResponse? response;
    final result = await _repository.submitMedicalActReport(
      actId: actId,
      data: data,
    );

    await result.fold(
      onSuccess: (res) {
        response = res;
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return response;
  }

  // =========================================================================
  // Supprimer un acte médical
  // =========================================================================

  Future<bool> deleteMedicalAct(String actId) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.deleteMedicalAct(actId);

    bool success = false;
    await result.fold(
      onSuccess: (_) {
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
  // Délivrance d'ordonnance
  // =========================================================================

  Future<PrescriptionDispenseResponse?> dispensePrescription({
    required String prescriptionId,
    required DispenseFormData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    PrescriptionDispenseResponse? response;
    final result = await _repository.dispensePrescription(
      prescriptionId: prescriptionId,
      data: data,
    );

    await result.fold(
      onSuccess: (res) {
        response = res;
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return response;
  }

  // =========================================================================
  // Pièces jointes
  // =========================================================================

  Future<bool> uploadAttachment({
    required String reportId,
    required File file,
    String? category,
    String? description,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.uploadAttachment(
      reportId: reportId,
      file: file,
      category: category,
      description: description,
    );

    bool success = false;
    await result.fold(
      onSuccess: (_) {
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

  Future<bool> deleteAttachment(String attachmentId) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.deleteAttachment(attachmentId);

    bool success = false;
    await result.fold(
      onSuccess: (_) {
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
  // Helpers
  // =========================================================================

  void clearMedicalRecord() {
    _medicalRecord = null;
    _recordState = ViewState.initial;
    _recordFailure = null;
    notifyListeners();
  }

  void clearConsultation() {
    _currentConsultation = null;
    _consultationState = ViewState.initial;
    _consultationFailure = null;
    notifyListeners();
  }

  void clearActionFailure() {
    _actionFailure = null;
    notifyListeners();
  }
}