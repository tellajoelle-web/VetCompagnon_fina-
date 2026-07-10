import 'package:flutter/foundation.dart';

import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/repositories/medical_repository.dart';

class MedicalProvider extends ChangeNotifier {
  final MedicalRepository _repo;
  MedicalProvider(this._repo);

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Crée une consultation directe.
  Future<bool> createConsultation({
    required String animalId,
    String? appointmentId,
    double? weight,
    int? heartRate,
    int? respiratoryRate,
    double? temperature,
    String? mucousMembranes,
    String? generalState,
    String? ownerComplaint,
    String? symptoms,
    String? suspicion,
    String? exams,
    String? diagnosis,
    String? evolution,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.createConsultation(
      animalId: animalId,
      appointmentId: appointmentId,
      weight: weight,
      heartRate: heartRate,
      respiratoryRate: respiratoryRate,
      temperature: temperature,
      mucousMembranes: mucousMembranes,
      generalState: generalState,
      ownerComplaint: ownerComplaint,
      symptoms: symptoms,
      suspicion: suspicion,
      exams: exams,
      diagnosis: diagnosis,
      evolution: evolution,
      notes: notes,
    );
    _isLoading = false;
    if (result is Failure) _error = (result as Failure).message;
    notifyListeners();
    return result is Success;
  }

  /// Enregistre le rapport d'un acte médical (tous types confondus).
  Future<bool> saveMedicalReport(
    String medicalActId, {
    double? weight,
    double? temperature,
    String? notes,
    double? billingPrice,
    double? billingTaxRate,
    required Map<String, dynamic> reportData,
    String? nextVaccinationDatetime,
    List<int>? reminderHours,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.saveMedicalReport(
      medicalActId,
      weight: weight,
      temperature: temperature,
      notes: notes,
      billingPrice: billingPrice,
      billingTaxRate: billingTaxRate,
      reportData: reportData,
      nextVaccinationDatetime: nextVaccinationDatetime,
      reminderHours: reminderHours,
    );
    _isLoading = false;
    if (result is Failure) _error = (result as Failure).message;
    notifyListeners();
    return result is Success;
  }

  /// Ajoute des traitements à une consultation.
  Future<bool> addTreatments(String consultationId, List<Map<String, dynamic>> treatments) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.addTreatments(consultationId, treatments);
    _isLoading = false;
    if (result is Failure) _error = (result as Failure).message;
    notifyListeners();
    return result is Success;
  }

  /// Délivre une ordonnance.
  Future<bool> dispensePrescription(String prescriptionId, List<Map<String, dynamic>> items) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    final result = await _repo.dispensePrescription(prescriptionId, items);
    _isLoading = false;
    if (result is Failure) _error = (result as Failure).message;
    notifyListeners();
    return result is Success;
  }
}
