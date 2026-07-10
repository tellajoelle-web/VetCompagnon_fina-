import 'package:flutter/foundation.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/staff_model.dart';
import 'package:vetcompagnon/data/repositories/staff_repository.dart';

class StaffProvider extends ChangeNotifier {
  final StaffRepository _repo;
  StaffProvider(this._repo);

  List<StaffModel> _staff = [];
  bool _isLoading = false;
  String? _error;
  String _statusFilter = 'all';

  List<StaffModel> get staff => _staff;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;

  Future<void> loadStaff() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _repo.getStaff(
        status: _statusFilter != 'all' ? _statusFilter : null,
      );
      switch (result) {
        case Success(:final data):
          _staff = data;
          _error = null;
        case Failure(:final message):
          _error = message;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setStatusFilter(String s) {
    _statusFilter = s;
    notifyListeners();
    loadStaff();
  }

  Future<bool> inviteStaff({
    required String firstName,
    required String lastName,
    required String email,
    String? phone,
    required String role,
  }) async {
    final result = await _repo.inviteStaff(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      role: role,
    );
    switch (result) {
      case Success():
        await loadStaff();
        return true;
      case Failure(:final message):
        _error = message;
        notifyListeners();
        return false;
    }
  }

  Future<bool> revokeStaff(String id) async {
    final result = await _repo.revokeStaff(id);
    switch (result) {
      case Success():
        await loadStaff();
        return true;
      case Failure(:final message):
        _error = message;
        notifyListeners();
        return false;
    }
  }

  Future<bool> reactivateStaff(String id) async {
    final result = await _repo.reactivateStaff(id);
    switch (result) {
      case Success():
        await loadStaff();
        return true;
      case Failure(:final message):
        _error = message;
        notifyListeners();
        return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
