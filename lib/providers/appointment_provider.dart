import 'package:flutter/foundation.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/appointment_model.dart';
import 'package:vetcompagnon/data/repositories/appointment_repository.dart';

class AppointmentProvider extends ChangeNotifier {
  final AppointmentRepository _repo;
  AppointmentProvider(this._repo);

  List<AppointmentModel> _appointments = [];
  bool _isLoading = false;
  String? _error;
  String _statusFilter = '';

  List<AppointmentModel> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;

  Future<void> loadAppointments({String? startDate, String? endDate}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.getAppointments(
      status: _statusFilter.isEmpty ? null : _statusFilter,
      startDate: startDate,
      endDate: endDate,
    );
    switch (result) {
      case Success(:final data):
        _appointments = data;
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

  Future<void> refresh() async => loadAppointments();

  Future<bool> createAppointment({
    required String animalId,
    required String date,
    required String motif,
    required String type,
    String? signalementId,
  }) async {
    final result = await _repo.createAppointment(
      animalId: animalId,
      date: date,
      motif: motif,
      type: type,
      signalementId: signalementId,
    );
    if (result is Success) {
      await refresh();
      return true;
    }
    return false;
  }

  Future<bool> cancelAppointment(String id, String reason) async {
    final result = await _repo.cancelAppointment(id, cancelReason: reason);
    if (result is Success) {
      await refresh();
      return true;
    }
    return false;
  }

  Future<bool> completeAppointment(String id) async {
    final result = await _repo.completeAppointment(id);
    if (result is Success) {
      await refresh();
      return true;
    }
    return false;
  }

  Future<bool> startAppointment(String id) async {
    final result = await _repo.startAppointment(id);
    if (result is Success) {
      await refresh();
      return true;
    }
    return false;
  }

  Future<Map<String, dynamic>?> getSummary(String id) async {
    final result = await _repo.getAppointmentSummary(id);
    if (result is Success) return result.data;
    return null;
  }
}
