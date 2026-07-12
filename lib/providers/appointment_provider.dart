/// Provider de gestion des rendez-vous.
///
/// Gère :
/// - Liste des RDV (agenda)
/// - Détail / Summary consolidé
/// - CRUD + start / complete / cancel
/// - Mes RDV (CLIENT)
library;

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/utils/result.dart';
import '../data/models/appointment_model.dart';
import '../data/models/medical_record_model.dart';
import '../data/repositories/appointment_repository.dart';

enum ViewState { initial, loading, success, error }

/// Provider de gestion des rendez-vous.
class AppointmentProvider extends ChangeNotifier {
  final AppointmentRepository _appointmentRepository;

  AppointmentProvider({required AppointmentRepository appointmentRepository})
      : _appointmentRepository = appointmentRepository;

  // =========================================================================
  // État — Liste
  // =========================================================================

  ViewState _listState = ViewState.initial;
  ViewState get listState => _listState;

  List<AppointmentModel> _appointments = [];
  List<AppointmentModel> get appointments => _appointments;

  Failure? _listFailure;
  Failure? get listFailure => _listFailure;

  // =========================================================================
  // État — Détail
  // =========================================================================

  ViewState _detailState = ViewState.initial;
  ViewState get detailState => _detailState;

  AppointmentModel? _currentAppointment;
  AppointmentModel? get currentAppointment => _currentAppointment;

  AppointmentSummaryFullModel? _currentSummary;
  AppointmentSummaryFullModel? get currentSummary => _currentSummary;

  Failure? _detailFailure;
  Failure? get detailFailure => _detailFailure;

  // =========================================================================
  // État — Mes RDV (CLIENT)
  // =========================================================================

  List<AppointmentModel> _upcomingAppointments = [];
  List<AppointmentModel> get upcomingAppointments => _upcomingAppointments;

  List<AppointmentModel> _pastAppointments = [];
  List<AppointmentModel> get pastAppointments => _pastAppointments;

  // =========================================================================
  // État — Actions
  // =========================================================================

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  Failure? _actionFailure;
  Failure? get actionFailure => _actionFailure;

  // =========================================================================
  // Liste (agenda VET/SUPERVISOR)
  // =========================================================================

  Future<void> loadAppointments({
    String? startDate,
    String? endDate,
    String? status,
  }) async {
    _listState = ViewState.loading;
    _listFailure = null;
    notifyListeners();

    final result = await _appointmentRepository.listAppointments(
      startDate: startDate,
      endDate: endDate,
      status: status,
    );

    await result.fold(
      onSuccess: (list) {
        _appointments = list;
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

  Future<void> loadAppointmentDetail(String id) async {
    _detailState = ViewState.loading;
    _detailFailure = null;
    notifyListeners();

    final result = await _appointmentRepository.getAppointment(id);

    await result.fold(
      onSuccess: (appointment) {
        _currentAppointment = appointment;
        _detailState = ViewState.success;
      },
      onError: (failure) {
        _detailFailure = failure;
        _detailState = ViewState.error;
      },
    );

    notifyListeners();
  }

  Future<void> loadAppointmentSummary(String id) async {
    _detailState = ViewState.loading;
    _detailFailure = null;
    notifyListeners();

    final result = await _appointmentRepository.getAppointmentSummary(id);

    await result.fold(
      onSuccess: (summary) {
        _currentSummary = summary;
        _currentAppointment = summary.appointment;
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
  // Mes RDV (CLIENT)
  // =========================================================================

  Future<void> loadMyAppointments() async {
    _listState = ViewState.loading;
    _listFailure = null;
    notifyListeners();

    final result = await _appointmentRepository.getMyAppointments();

    await result.fold(
      onSuccess: (data) {
        _upcomingAppointments = data.upcoming;
        _pastAppointments = data.past;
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
  // CRUD
  // =========================================================================

  Future<bool> createAppointment(AppointmentFormData data) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _appointmentRepository.createAppointment(data);

    bool success = false;
    await result.fold(
      onSuccess: (appointment) {
        _appointments = [appointment, ..._appointments];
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

  Future<bool> updateAppointment(
      String id,
      AppointmentUpdateData data,
      ) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _appointmentRepository.updateAppointment(id, data);

    bool success = false;
    await result.fold(
      onSuccess: (appointment) {
        final index = _appointments.indexWhere((a) => a.id == id);
        if (index != -1) {
          _appointments[index] = appointment;
        }
        if (_currentAppointment?.id == id) {
          _currentAppointment = appointment;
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

  Future<bool> cancelAppointment({
    required String id,
    required String cancelReason,
  }) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _appointmentRepository.cancelAppointment(
      id: id,
      cancelReason: cancelReason,
    );

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        _appointments.removeWhere((a) => a.id == id);
        if (_currentAppointment?.id == id) {
          _currentAppointment = null;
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
  // Workflows
  // =========================================================================

  /// Démarre un RDV et retourne les actes médicaux initialisés.
  Future<AppointmentStartResponse?> startAppointment(String id) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    AppointmentStartResponse? response;
    final result = await _appointmentRepository.startAppointment(id);

    await result.fold(
      onSuccess: (data) {
        response = data;
        // Met à jour le RDV dans la liste
        final index = _appointments.indexWhere((a) => a.id == id);
        if (index != -1) {
          _appointments[index] = data.appointment;
        }
        if (_currentAppointment?.id == id) {
          _currentAppointment = data.appointment;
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

  Future<bool> completeAppointment(String id) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    final result = await _appointmentRepository.completeAppointment(id);

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        final index = _appointments.indexWhere((a) => a.id == id);
        if (index != -1) {
          _appointments[index] = _appointments[index].copyWith(
            status: 'COMPLETED',
          );
        }
        if (_currentAppointment?.id == id) {
          _currentAppointment = _currentAppointment!.copyWith(
            status: 'COMPLETED',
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

  void clearCurrentAppointment() {
    _currentAppointment = null;
    _currentSummary = null;
    _detailState = ViewState.initial;
    _detailFailure = null;
    notifyListeners();
  }

  void clearActionFailure() {
    _actionFailure = null;
    notifyListeners();
  }
}