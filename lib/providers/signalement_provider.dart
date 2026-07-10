import 'package:flutter/foundation.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/signalement_model.dart';
import 'package:vetcompagnon/data/repositories/signalement_repository.dart';

class SignalementProvider extends ChangeNotifier {
  final SignalementRepository _repo;
  SignalementProvider(this._repo);

  List<SignalementModel> _signalements = [];
  bool _isLoading = false;
  String? _error;
  String _statusFilter = '';

  List<SignalementModel> get signalements => _signalements;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;

  Future<void> loadSignalements() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.getSignalements(
      status: _statusFilter.isEmpty ? null : _statusFilter,
    );
    switch (result) {
      case Success(:final data):
        _signalements = data;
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

  Future<void> refresh() async => loadSignalements();

  // status: IN_PROGRESS or RESOLVED
  Future<bool> updateStatus(String id, String status) async {
    final result = await _repo.updateStatus(id, status: status);
    if (result is Success) {
      await refresh();
      return true;
    }
    return false;
  }
}
