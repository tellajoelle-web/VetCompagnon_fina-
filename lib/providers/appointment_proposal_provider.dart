import 'package:flutter/foundation.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/appointment_proposal_model.dart';
import 'package:vetcompagnon/data/repositories/appointment_proposal_repository.dart';

class AppointmentProposalProvider extends ChangeNotifier {
  final AppointmentProposalRepository _repo;
  AppointmentProposalProvider(this._repo);

  List<AppointmentProposal> _proposals = [];
  bool _isLoading = false;
  String? _error;
  String _statusFilter = '';

  List<AppointmentProposal> get proposals => _proposals;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;

  Future<void> loadProposals() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.getProposals(
      status: _statusFilter.isEmpty ? null : _statusFilter,
    );
    switch (result) {
      case Success(:final data):
        _proposals = data;
      case Failure(:final message):
        _error = message;
    }
    _isLoading = false;
    notifyListeners();
  }

  void setStatusFilter(String s) {
    _statusFilter = s;
    notifyListeners();
  }

  Future<void> refresh() async => loadProposals();

  // action: ACCEPT or RESCHEDULE
  Future<bool> respondToProposal(
    String id,
    String action, {
    String? newDate,
  }) async {
    final result = await _repo.respondToProposal(
      id,
      action: action,
      newDate: newDate,
    );
    if (result is Success) {
      await refresh();
      return true;
    }
    return false;
  }
}
