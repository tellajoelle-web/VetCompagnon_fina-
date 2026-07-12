/// Provider de gestion des propositions de rendez-vous.
library;

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/utils/result.dart';
import '../data/models/appointment_model.dart';
import '../data/models/appointment_proposal_model.dart';
import '../data/repositories/appointment_proposal_repository.dart';

enum ViewState { initial, loading, success, error }

/// Provider de gestion des propositions de RDV.
class AppointmentProposalProvider extends ChangeNotifier {
  final AppointmentProposalRepository _repository;

  AppointmentProposalProvider({
    required AppointmentProposalRepository repository,
  }) : _repository = repository;

  // =========================================================================
  // État
  // =========================================================================

  ViewState _listState = ViewState.initial;
  ViewState get listState => _listState;

  List<AppointmentProposalModel> _proposals = [];
  List<AppointmentProposalModel> get proposals => _proposals;

  Failure? _listFailure;
  Failure? get listFailure => _listFailure;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  Failure? _actionFailure;
  Failure? get actionFailure => _actionFailure;

  // =========================================================================
  // Liste (VET/SUPERVISOR)
  // =========================================================================

  Future<void> loadProposals({String? status}) async {
    _listState = ViewState.loading;
    _listFailure = null;
    notifyListeners();

    final result = await _repository.listProposals(status: status);

    await result.fold(
      onSuccess: (list) {
        _proposals = list;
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
  // Soumettre (CLIENT)
  // =========================================================================

  Future<bool> submitProposal(ProposalFormData data) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.submitProposal(data);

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
  // Répondre (VET/SUPERVISOR)
  // =========================================================================

  Future<ProposalResponseResult?> respondToProposal({
    required String proposalId,
    required ProposalResponseData data,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    ProposalResponseResult? response;
    final result = await _repository.respondToProposal(
      proposalId: proposalId,
      data: data,
    );

    await result.fold(
      onSuccess: (res) {
        response = res;
        // Met à jour ou retire la proposition de la liste
        if (data.action == 'ACCEPT') {
          _proposals.removeWhere((p) => p.id == proposalId);
        } else {
          final index = _proposals.indexWhere((p) => p.id == proposalId);
          if (index != -1 && res.proposal != null) {
            _proposals[index] = res.proposal!;
          }
        }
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
  // Helpers
  // =========================================================================

  void clearActionFailure() {
    _actionFailure = null;
    notifyListeners();
  }
}