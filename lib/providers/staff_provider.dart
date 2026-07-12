/// Provider de gestion du staff clinique.
///
/// Gère :
/// - Liste du staff
/// - Invitation (VET)
/// - Révocation / Réactivation
/// - Clients fictifs
library;

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/utils/result.dart';
import '../data/models/staff_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/staff_repository.dart';

enum ViewState { initial, loading, success, error }

/// Provider de gestion du staff.
class StaffProvider extends ChangeNotifier {
  final StaffRepository _repository;

  StaffProvider({required StaffRepository repository}) : _repository = repository;

  // =========================================================================
  // État — Liste
  // =========================================================================

  ViewState _listState = ViewState.initial;
  ViewState get listState => _listState;

  List<StaffModel> _staff = [];
  List<StaffModel> get staff => _staff;

  Failure? _listFailure;
  Failure? get listFailure => _listFailure;

  // =========================================================================
  // État — Actions
  // =========================================================================

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  Failure? _actionFailure;
  Failure? get actionFailure => _actionFailure;

  // =========================================================================
  // Liste
  // =========================================================================

  Future<void> loadStaff({String? status}) async {
    _listState = ViewState.loading;
    _listFailure = null;
    notifyListeners();

    final result = await _repository.listStaff(status: status);

    await result.fold(
      onSuccess: (list) {
        _staff = list;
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
  // Inviter
  // =========================================================================

  Future<StaffModel?> inviteStaff(StaffInviteData data) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    StaffModel? invited;
    final result = await _repository.inviteStaff(data);

    await result.fold(
      onSuccess: (staff) {
        invited = staff;
        _staff = [staff, ..._staff];
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return invited;
  }

  // =========================================================================
  // Révoquer
  // =========================================================================

  Future<bool> revokeStaff(String staffId) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.revokeStaff(staffId);

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        final index = _staff.indexWhere((s) => s.id == staffId);
        if (index != -1) {
          _staff[index] = _staff[index].copyWith(
            status: 'SUSPENDED',
            deletedAt: DateTime.now(),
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
  // Réactiver
  // =========================================================================

  Future<bool> reactivateStaff(String staffId) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _repository.reactivateStaff(staffId);

    bool success = false;
    await result.fold(
      onSuccess: (staff) {
        final index = _staff.indexWhere((s) => s.id == staffId);
        if (index != -1) {
          _staff[index] = staff;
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
  // Clients fictifs
  // =========================================================================

  Future<UserModel?> createFictiveClient({
    required String firstName,
    required String lastName,
    required String email,
    String? phone,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    UserModel? created;
    final result = await _repository.createFictiveClient(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
    );

    await result.fold(
      onSuccess: (user) {
        created = user;
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return created;
  }

  // =========================================================================
  // Helpers
  // =========================================================================

  void clearActionFailure() {
    _actionFailure = null;
    notifyListeners();
  }
}