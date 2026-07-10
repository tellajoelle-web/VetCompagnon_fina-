import 'package:flutter/foundation.dart';

import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/hospitalization_model.dart';
import 'package:vetcompagnon/data/repositories/hospitalization_repository.dart';

class HospitalizationProvider extends ChangeNotifier {
  final HospitalizationRepository _repo;
  HospitalizationProvider(this._repo);

  List<HospitalizationModel> _hospitalizations = [];
  bool _isLoading = false;
  String? _error;

  List<HospitalizationModel> get hospitalizations => _hospitalizations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadHospitalizations({String status = 'ADMITTED'}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.getHospitalizations(status: status);
    switch (result) {
      case Success(:final data):
        _hospitalizations = data;
      case Failure(:final message):
        _error = message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() => loadHospitalizations();

  Future<HospitalizationModel?> getDetail(String id) async {
    final result = await _repo.getHospitalization(id);
    if (result is Success) return result.data;
    if (result is Failure) _error = (result as Failure).message;
    return null;
  }

  Future<bool> addLog(String id, Map<String, dynamic> data) async {
    final result = await _repo.addLog(
      id,
      weight: data['weight'] as double?,
      temperature: data['temperature'] as double?,
      heartRate: data['heart_rate'] as int?,
      respiratoryRate: data['respiratory_rate'] as int?,
      appetite: data['appetite'] as String?,
      behavior: data['behavior'] as String?,
      urination: data['urination'] as String?,
      defecation: data['defecation'] as String?,
      treatmentsGiven: data['treatments_given'] as String?,
      observations: data['observations'] as String?,
    );
    if (result is Failure) _error = (result as Failure).message;
    return result is Success;
  }

  Future<bool> discharge(String id, String summary, String instructions) async {
    final result = await _repo.discharge(id, dischargeSummary: summary, dischargeInstructions: instructions);
    if (result is Success) { await refresh(); return true; }
    if (result is Failure) _error = (result as Failure).message;
    return false;
  }

  Future<bool> billStay(String id, double pricePerNight, double treatmentCharges, {String? notes}) async {
    final result = await _repo.billStay(id, pricePerNight: pricePerNight, treatmentCharges: treatmentCharges, notes: notes);
    if (result is Success) { await refresh(); return true; }
    if (result is Failure) _error = (result as Failure).message;
    return false;
  }
}
