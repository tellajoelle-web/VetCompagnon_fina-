/// Provider de gestion des signalements médicaux.
///
/// Gère :
/// - Liste des signalements (CLIENT et VET/SUPERVISOR)
/// - Détail d'un signalement
/// - Création avec upload de médias (multipart)
/// - Mise à jour du statut (VET/SUPERVISOR)
library;

import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/utils/result.dart';
import '../data/models/signalement_model.dart';
import '../data/repositories/signalement_repository.dart';

enum ViewState { initial, loading, success, error }

/// Provider de gestion des signalements.
class SignalementProvider extends ChangeNotifier {
  final SignalementRepository _repository;

  SignalementProvider({required SignalementRepository repository})
      : _repository = repository;

  // =========================================================================
  // État — Liste
  // =========================================================================

  ViewState _listState = ViewState.initial;
  ViewState get listState => _listState;

  List<SignalementModel> _signalements = [];
  List<SignalementModel> get signalements => _signalements;

  Failure? _listFailure;
  Failure? get listFailure => _listFailure;

  // =========================================================================
  // État — Détail
  // =========================================================================

  ViewState _detailState = ViewState.initial;
  ViewState get detailState => _detailState;

  SignalementModel? _currentSignalement;
  SignalementModel? get currentSignalement => _currentSignalement;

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
  // Liste — CLIENT (mes signalements)
  // =========================================================================

  Future<void> loadMySignalements() async {
    _listState = ViewState.loading;
    _listFailure = null;
    notifyListeners();

    final result = await _repository.listMySignalements();

    await result.fold(
      onSuccess: (list) {
        _signalements = list;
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
  // Liste — VET/SUPERVISOR (signalements reçus)
  // =========================================================================

  Future<void> loadClinicSignalements({String? status}) async {
    _listState = ViewState.loading;
    _listFailure = null;
    notifyListeners();

    final result = await _repository.listClinicSignalements(status: status);

    await result.fold(
      onSuccess: (list) {
        _signalements = list;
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
  // Détail
  // =========================================================================

  Future<void> loadSignalementDetail(String id) async {
    _detailState = ViewState.loading;
    _detailFailure = null;
    notifyListeners();

    final result = await _repository.getSignalement(id);

    await result.fold(
      onSuccess: (signalement) {
        _currentSignalement = signalement;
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
  // Créer (CLIENT)
  // =========================================================================

  Future<bool> createSignalement({
    required SignalementFormData data,
    List<File>? media,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.createSignalement(
      data: data,
      media: media,
    );

    bool success = false;
    await result.fold(
      onSuccess: (signalement) {
        _signalements = [signalement, ..._signalements];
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
  // Mettre à jour le statut (VET/SUPERVISOR)
  // =========================================================================

  Future<bool> updateStatus({
    required String id,
    required String status,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.updateSignalementStatus(
      id: id,
      status: status,
    );

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        // Met à jour dans la liste
        final index = _signalements.indexWhere((s) => s.id == id);
        if (index != -1) {
          _signalements[index] = _signalements[index].copyWith(
            status: status,
          );
        }
        // Met à jour le détail
        if (_currentSignalement?.id == id) {
          _currentSignalement = _currentSignalement!.copyWith(
            status: status,
          );
        }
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

  void clearCurrentSignalement() {
    _currentSignalement = null;
    _detailState = ViewState.initial;
    _detailFailure = null;
    notifyListeners();
  }

  void clearActionFailure() {
    _actionFailure = null;
    notifyListeners();
  }
}