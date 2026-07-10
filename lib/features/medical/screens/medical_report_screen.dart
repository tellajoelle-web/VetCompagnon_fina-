import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/providers/medical_provider.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';
import 'package:vetcompagnon/shared/widgets/app_button.dart';
import 'package:vetcompagnon/shared/widgets/app_text_field.dart';

/// Écran d'enregistrement du rapport d'un acte médical.
///
/// Gère dynamiquement les 9 types d'actes :
/// CONSULTATION, VACCINATION, SURGERY, EMERGENCY, FOLLOW_UP,
/// GROOMING, RADIOLOGY, ANALYSIS, OTHER.
class MedicalReportScreen extends StatefulWidget {
  const MedicalReportScreen({
    super.key,
    required this.medicalActId,
    required this.actType,
  });

  final String medicalActId;
  final String actType;

  @override
  State<MedicalReportScreen> createState() => _MedicalReportScreenState();
}

class _MedicalReportScreenState extends State<MedicalReportScreen> {
  // Tronc commun
  final _weightCtrl = TextEditingController();
  final _temperatureCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _billingCtrl = TextEditingController();

  // Vaccination
  final _vaccineNameCtrl = TextEditingController();
  final _vaccineLotCtrl = TextEditingController();
  final _vaccineExpiryCtrl = TextEditingController();
  final _vaccineManufacturerCtrl = TextEditingController();
  final _injectionSiteCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final _reactionsCtrl = TextEditingController();
  final _preVaccCheckCtrl = TextEditingController();

  // Consultation
  final _chiefComplaintCtrl = TextEditingController();
  final _symptomsCtrl = TextEditingController();
  final _mucousCtrl = TextEditingController();
  final _generalStateCtrl = TextEditingController();
  final _physicalExamCtrl = TextEditingController();
  final _suspectedCtrl = TextEditingController();
  final _finalDiagnosisCtrl = TextEditingController();
  final _complementaryCtrl = TextEditingController();
  final _heartRateCtrl = TextEditingController();
  final _respRateCtrl = TextEditingController();

  // Surgery
  final _surgeryTypeCtrl = TextEditingController();
  final _indicationCtrl = TextEditingController();
  final _preOpHeartCtrl = TextEditingController();
  final _asaCtrl = TextEditingController();
  final _premedicationCtrl = TextEditingController();
  final _inductionCtrl = TextEditingController();
  final _maintenanceCtrl = TextEditingController();
  final _analgesiaCtrl = TextEditingController();
  final _surgicalReportCtrl = TextEditingController();
  final _complicationsCtrl = TextEditingController();
  final _sutureTypeCtrl = TextEditingController();
  final _postOpCtrl = TextEditingController();
  final _followUpInstrCtrl = TextEditingController();

  // Emergency
  final _arrivalModeCtrl = TextEditingController();
  final _emergencyComplaintCtrl = TextEditingController();
  final _triageLevelCtrl = TextEditingController();
  final _consciousnessCtrl = TextEditingController();
  final _bloodPressureCtrl = TextEditingController();
  final _spo2Ctrl = TextEditingController();
  final _emergencyProceduresCtrl = TextEditingController();
  final _emergencyTreatmentCtrl = TextEditingController();
  final _stabilizationCtrl = TextEditingController();
  final _prognosisCtrl = TextEditingController();
  final _outcomeCtrl = TextEditingController();

  // Follow-up
  final _followUpReasonCtrl = TextEditingController();
  final _evolutionCtrl = TextEditingController();
  final _currentSymptomsCtrl = TextEditingController();
  final _examFindingsCtrl = TextEditingController();
  final _woundHealingCtrl = TextEditingController();
  final _clinicalStatusCtrl = TextEditingController();
  final _treatmentAdjustmentCtrl = TextEditingController();

  // Grooming
  final _coatConditionCtrl = TextEditingController();
  final _skinConditionCtrl = TextEditingController();
  final _shampooCtrl = TextEditingController();
  final _haircutCtrl = TextEditingController();
  final _behaviorCtrl = TextEditingController();
  final _groomingFreqCtrl = TextEditingController();
  final _homeCareCtrl = TextEditingController();

  // Radiology
  final _examTypeCtrl = TextEditingController();
  final _anatomicalRegionCtrl = TextEditingController();
  final _radiologyIndicationCtrl = TextEditingController();
  final _numViewsCtrl = TextEditingController();
  final _projectionsCtrl = TextEditingController();
  final _normalStructuresCtrl = TextEditingController();
  final _abnormalitiesCtrl = TextEditingController();
  final _radioDiagnosisCtrl = TextEditingController();
  final _certaintyLevelCtrl = TextEditingController();
  final _recommendationsCtrl = TextEditingController();

  // Analysis
  final _analysisTypeCtrl = TextEditingController();
  final _sampleTypeCtrl = TextEditingController();
  final _sampleSiteCtrl = TextEditingController();
  final _labNameCtrl = TextEditingController();
  final _biologicalConclusionCtrl = TextEditingController();

  // Other
  final _customTypeCtrl = TextEditingController();
  final _otherReasonCtrl = TextEditingController();
  final _proceduresPerformedCtrl = TextEditingController();
  final _observationsCtrl = TextEditingController();

  bool _isLoading = false;
  bool _bathGiven = false;
  bool _nailTrimming = false;
  bool _isEmergency = false;
  bool _fasting = false;
  bool _sedationUsed = false;

  String get _actTypeLabel {
    const labels = {
      'CONSULTATION': 'Consultation',
      'VACCINATION': 'Vaccination',
      'SURGERY': 'Chirurgie',
      'EMERGENCY': 'Urgence',
      'FOLLOW_UP': 'Suivi',
      'GROOMING': 'Toilettage',
      'RADIOLOGY': 'Radiologie',
      'ANALYSIS': 'Analyse',
      'OTHER': 'Autre',
    };
    return labels[widget.actType] ?? widget.actType;
  }

  @override
  void dispose() {
    // Dispose all controllers
    for (final c in [_weightCtrl, _temperatureCtrl, _notesCtrl, _billingCtrl,
      _vaccineNameCtrl, _vaccineLotCtrl, _vaccineExpiryCtrl, _vaccineManufacturerCtrl,
      _injectionSiteCtrl, _dosageCtrl, _reactionsCtrl, _preVaccCheckCtrl,
      _chiefComplaintCtrl, _symptomsCtrl, _mucousCtrl, _generalStateCtrl,
      _physicalExamCtrl, _suspectedCtrl, _finalDiagnosisCtrl, _complementaryCtrl,
      _heartRateCtrl, _respRateCtrl, _surgeryTypeCtrl, _indicationCtrl,
      _preOpHeartCtrl, _asaCtrl, _premedicationCtrl, _inductionCtrl,
      _maintenanceCtrl, _analgesiaCtrl, _surgicalReportCtrl, _complicationsCtrl,
      _sutureTypeCtrl, _postOpCtrl, _followUpInstrCtrl, _arrivalModeCtrl,
      _emergencyComplaintCtrl, _triageLevelCtrl, _consciousnessCtrl,
      _bloodPressureCtrl, _spo2Ctrl, _emergencyProceduresCtrl, _emergencyTreatmentCtrl,
      _stabilizationCtrl, _prognosisCtrl, _outcomeCtrl, _followUpReasonCtrl,
      _evolutionCtrl, _currentSymptomsCtrl, _examFindingsCtrl, _woundHealingCtrl,
      _clinicalStatusCtrl, _treatmentAdjustmentCtrl, _coatConditionCtrl,
      _skinConditionCtrl, _shampooCtrl, _haircutCtrl, _behaviorCtrl,
      _groomingFreqCtrl, _homeCareCtrl, _examTypeCtrl, _anatomicalRegionCtrl,
      _radiologyIndicationCtrl, _numViewsCtrl, _projectionsCtrl, _normalStructuresCtrl,
      _abnormalitiesCtrl, _radioDiagnosisCtrl, _certaintyLevelCtrl, _recommendationsCtrl,
      _analysisTypeCtrl, _sampleTypeCtrl, _sampleSiteCtrl, _labNameCtrl,
      _biologicalConclusionCtrl, _customTypeCtrl, _otherReasonCtrl,
      _proceduresPerformedCtrl, _observationsCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _buildReportData() {
    switch (widget.actType) {
      case 'CONSULTATION':
        return {
          if (_notEmpty(_chiefComplaintCtrl)) 'chief_complaint': _chiefComplaintCtrl.text.trim(),
          if (_notEmpty(_symptomsCtrl)) 'observed_symptoms': _symptomsCtrl.text.trim(),
          if (_notEmpty(_mucousCtrl)) 'mucous_membranes': _mucousCtrl.text.trim(),
          if (_notEmpty(_generalStateCtrl)) 'general_condition': _generalStateCtrl.text.trim(),
          if (_notEmpty(_physicalExamCtrl)) 'physical_examination': _physicalExamCtrl.text.trim(),
          if (_notEmpty(_suspectedCtrl)) 'suspected_diagnosis': _suspectedCtrl.text.trim(),
          if (_notEmpty(_finalDiagnosisCtrl)) 'final_diagnosis': _finalDiagnosisCtrl.text.trim(),
          if (_notEmpty(_complementaryCtrl)) 'complementary_notes': _complementaryCtrl.text.trim(),
        };
      case 'VACCINATION':
        return {
          if (_notEmpty(_vaccineNameCtrl)) 'vaccine_name': _vaccineNameCtrl.text.trim(),
          if (_notEmpty(_vaccineLotCtrl)) 'vaccine_lot': _vaccineLotCtrl.text.trim(),
          if (_notEmpty(_vaccineExpiryCtrl)) 'vaccine_expiry': _vaccineExpiryCtrl.text.trim(),
          if (_notEmpty(_vaccineManufacturerCtrl)) 'vaccine_manufacturer': _vaccineManufacturerCtrl.text.trim(),
          if (_notEmpty(_injectionSiteCtrl)) 'injection_site': _injectionSiteCtrl.text.trim(),
          if (_notEmpty(_dosageCtrl)) 'dosage': _dosageCtrl.text.trim(),
          if (_notEmpty(_reactionsCtrl)) 'reactions': _reactionsCtrl.text.trim(),
          if (_notEmpty(_preVaccCheckCtrl)) 'pre_vaccination_check': _preVaccCheckCtrl.text.trim(),
        };
      case 'SURGERY':
        return {
          if (_notEmpty(_surgeryTypeCtrl)) 'surgery_type': _surgeryTypeCtrl.text.trim(),
          if (_notEmpty(_indicationCtrl)) 'indication': _indicationCtrl.text.trim(),
          'is_emergency': _isEmergency,
          if (_notEmpty(_asaCtrl)) 'asa_classification': _asaCtrl.text.trim(),
          if (_notEmpty(_premedicationCtrl)) 'premedication': _premedicationCtrl.text.trim(),
          if (_notEmpty(_inductionCtrl)) 'induction': _inductionCtrl.text.trim(),
          if (_notEmpty(_maintenanceCtrl)) 'maintenance': _maintenanceCtrl.text.trim(),
          if (_notEmpty(_analgesiaCtrl)) 'analgesia_protocol': _analgesiaCtrl.text.trim(),
          if (_notEmpty(_surgicalReportCtrl)) 'surgical_report': _surgicalReportCtrl.text.trim(),
          if (_notEmpty(_complicationsCtrl)) 'complications': _complicationsCtrl.text.trim(),
          if (_notEmpty(_sutureTypeCtrl)) 'suture_type': _sutureTypeCtrl.text.trim(),
          if (_notEmpty(_postOpCtrl)) 'post_op_prescriptions': _postOpCtrl.text.trim(),
          if (_notEmpty(_followUpInstrCtrl)) 'follow_up_instructions': _followUpInstrCtrl.text.trim(),
        };
      case 'EMERGENCY':
        return {
          if (_notEmpty(_arrivalModeCtrl)) 'arrival_mode': _arrivalModeCtrl.text.trim(),
          if (_notEmpty(_emergencyComplaintCtrl)) 'chief_complaint': _emergencyComplaintCtrl.text.trim(),
          if (_notEmpty(_triageLevelCtrl)) 'triage_level': _triageLevelCtrl.text.trim(),
          if (_notEmpty(_consciousnessCtrl)) 'consciousness_level': _consciousnessCtrl.text.trim(),
          if (_notEmpty(_bloodPressureCtrl)) 'blood_pressure': _bloodPressureCtrl.text.trim(),
          if (_notEmpty(_spo2Ctrl)) 'spo2': int.tryParse(_spo2Ctrl.text.trim()),
          if (_notEmpty(_emergencyProceduresCtrl)) 'emergency_procedures': _emergencyProceduresCtrl.text.trim(),
          if (_notEmpty(_emergencyTreatmentCtrl)) 'emergency_treatment': _emergencyTreatmentCtrl.text.trim(),
          if (_notEmpty(_stabilizationCtrl)) 'stabilization_diagnosis': _stabilizationCtrl.text.trim(),
          if (_notEmpty(_prognosisCtrl)) 'initial_prognosis': _prognosisCtrl.text.trim(),
          if (_notEmpty(_outcomeCtrl)) 'outcome': _outcomeCtrl.text.trim(),
        };
      case 'FOLLOW_UP':
        return {
          if (_notEmpty(_followUpReasonCtrl)) 'follow_up_reason': _followUpReasonCtrl.text.trim(),
          if (_notEmpty(_evolutionCtrl)) 'evolution_description': _evolutionCtrl.text.trim(),
          if (_notEmpty(_currentSymptomsCtrl)) 'current_symptoms': _currentSymptomsCtrl.text.trim(),
          if (_notEmpty(_examFindingsCtrl)) 'examination_findings': _examFindingsCtrl.text.trim(),
          if (_notEmpty(_woundHealingCtrl)) 'wound_healing': _woundHealingCtrl.text.trim(),
          if (_notEmpty(_clinicalStatusCtrl)) 'clinical_status': _clinicalStatusCtrl.text.trim(),
          if (_notEmpty(_treatmentAdjustmentCtrl)) 'treatment_adjustment': _treatmentAdjustmentCtrl.text.trim(),
        };
      case 'GROOMING':
        return {
          if (_notEmpty(_coatConditionCtrl)) 'coat_condition': _coatConditionCtrl.text.trim(),
          if (_notEmpty(_skinConditionCtrl)) 'skin_condition': _skinConditionCtrl.text.trim(),
          'bath_given': _bathGiven,
          if (_notEmpty(_shampooCtrl)) 'shampoo_used': _shampooCtrl.text.trim(),
          if (_notEmpty(_haircutCtrl)) 'haircut_style': _haircutCtrl.text.trim(),
          'nail_trimming': _nailTrimming,
          if (_notEmpty(_behaviorCtrl)) 'behavior': _behaviorCtrl.text.trim(),
          if (_notEmpty(_groomingFreqCtrl)) 'grooming_frequency_recommendation': _groomingFreqCtrl.text.trim(),
          if (_notEmpty(_homeCareCtrl)) 'home_care_instructions': _homeCareCtrl.text.trim(),
        };
      case 'RADIOLOGY':
        return {
          if (_notEmpty(_examTypeCtrl)) 'exam_type': _examTypeCtrl.text.trim(),
          if (_notEmpty(_anatomicalRegionCtrl)) 'anatomical_region': _anatomicalRegionCtrl.text.trim(),
          if (_notEmpty(_radiologyIndicationCtrl)) 'indication': _radiologyIndicationCtrl.text.trim(),
          if (_notEmpty(_numViewsCtrl)) 'num_views': int.tryParse(_numViewsCtrl.text.trim()),
          if (_notEmpty(_projectionsCtrl)) 'projections': _projectionsCtrl.text.trim(),
          'sedation_used': _sedationUsed,
          if (_notEmpty(_normalStructuresCtrl)) 'normal_structures': _normalStructuresCtrl.text.trim(),
          if (_notEmpty(_abnormalitiesCtrl)) 'abnormalities_detected': _abnormalitiesCtrl.text.trim(),
          if (_notEmpty(_radioDiagnosisCtrl)) 'radiological_diagnosis': _radioDiagnosisCtrl.text.trim(),
          if (_notEmpty(_certaintyLevelCtrl)) 'certainty_level': _certaintyLevelCtrl.text.trim(),
          if (_notEmpty(_recommendationsCtrl)) 'recommendations': _recommendationsCtrl.text.trim(),
        };
      case 'ANALYSIS':
        return {
          if (_notEmpty(_analysisTypeCtrl)) 'analysis_type': _analysisTypeCtrl.text.trim(),
          if (_notEmpty(_sampleTypeCtrl)) 'sample_type': _sampleTypeCtrl.text.trim(),
          if (_notEmpty(_sampleSiteCtrl)) 'sample_site': _sampleSiteCtrl.text.trim(),
          if (_notEmpty(_labNameCtrl)) 'laboratory_name': _labNameCtrl.text.trim(),
          if (_notEmpty(_biologicalConclusionCtrl)) 'biological_conclusion': _biologicalConclusionCtrl.text.trim(),
          'fasting': _fasting,
        };
      case 'OTHER':
        return {
          if (_notEmpty(_customTypeCtrl)) 'custom_type': _customTypeCtrl.text.trim(),
          if (_notEmpty(_otherReasonCtrl)) 'reason': _otherReasonCtrl.text.trim(),
          if (_notEmpty(_proceduresPerformedCtrl)) 'procedures_performed': _proceduresPerformedCtrl.text.trim(),
          if (_notEmpty(_observationsCtrl)) 'observations': _observationsCtrl.text.trim(),
        };
      default:
        return {};
    }
  }

  bool _notEmpty(TextEditingController c) => c.text.trim().isNotEmpty;

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    final provider = context.read<MedicalProvider>();
    final ok = await provider.saveMedicalReport(
      widget.medicalActId,
      weight: double.tryParse(_weightCtrl.text.trim()),
      temperature: double.tryParse(_temperatureCtrl.text.trim()),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      billingPrice: double.tryParse(_billingCtrl.text.trim()),
      reportData: _buildReportData(),
    );
    if (mounted) {
      setState(() => _isLoading = false);
      if (ok) {
        AppSnackbars.success(context, 'Rapport enregistré avec succès');
        context.pop();
      } else {
        AppSnackbars.error(context, provider.error ?? 'Erreur');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Rapport — $_actTypeLabel')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _CommonSection(),
          const SizedBox(height: 16),
          _buildTypeSpecificFields(),
          const SizedBox(height: 16),
          _BillingSection(billingCtrl: _billingCtrl),
          const SizedBox(height: 24),
          AppButton(text: 'Enregistrer le rapport', onPressed: _submit, isLoading: _isLoading),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildTypeSpecificFields() {
    switch (widget.actType) {
      case 'CONSULTATION':
        return _Section(title: 'Consultation', children: [
          _f(_heartRateCtrl, 'Fréquence cardiaque (bpm)', keyboard: true),
          _f(_respRateCtrl, 'Fréquence respiratoire', keyboard: true),
          _f(_chiefComplaintCtrl, 'Motif principal (client)'),
          _f(_symptomsCtrl, 'Symptômes observés'),
          _f(_mucousCtrl, 'Muqueuses'),
          _f(_generalStateCtrl, 'État général'),
          _f(_physicalExamCtrl, 'Examen physique'),
          _f(_suspectedCtrl, 'Diagnostic suspecté'),
          _f(_finalDiagnosisCtrl, 'Diagnostic final'),
          _f(_complementaryCtrl, 'Notes complémentaires', multi: true),
        ]);
      case 'VACCINATION':
        return _Section(title: 'Vaccination', children: [
          _f(_vaccineNameCtrl, 'Nom du vaccin'),
          _f(_vaccineLotCtrl, 'Numéro de lot'),
          _f(_vaccineExpiryCtrl, 'Date d\'expiration (AAAA-MM-JJ)'),
          _f(_vaccineManufacturerCtrl, 'Fabricant'),
          _f(_injectionSiteCtrl, 'Site d\'injection'),
          _f(_dosageCtrl, 'Dosage'),
          _f(_reactionsCtrl, 'Réactions', multi: true),
          _f(_preVaccCheckCtrl, 'Contrôle pré-vaccinal', multi: true),
        ]);
      case 'SURGERY':
        return _Section(title: 'Chirurgie', children: [
          _f(_surgeryTypeCtrl, 'Type de chirurgie'),
          _f(_indicationCtrl, 'Indication'),
          SwitchListTile(
            title: const Text('Urgence'),
            value: _isEmergency,
            onChanged: (v) => setState(() => _isEmergency = v),
          ),
          _f(_preOpHeartCtrl, 'Fréquence cardiaque pré-op (bpm)', keyboard: true),
          _f(_asaCtrl, 'Classification ASA'),
          _f(_premedicationCtrl, 'Prémédication'),
          _f(_inductionCtrl, 'Induction'),
          _f(_maintenanceCtrl, 'Maintien anesthésique'),
          _f(_analgesiaCtrl, 'Protocole antalgique'),
          _f(_surgicalReportCtrl, 'Compte-rendu chirurgical', multi: true),
          _f(_complicationsCtrl, 'Complications', multi: true),
          _f(_sutureTypeCtrl, 'Type de suture'),
          _f(_postOpCtrl, 'Prescriptions post-op', multi: true),
          _f(_followUpInstrCtrl, 'Instructions de suivi', multi: true),
        ]);
      case 'EMERGENCY':
        return _Section(title: 'Urgence', children: [
          _f(_arrivalModeCtrl, 'Mode d\'arrivée'),
          _f(_emergencyComplaintCtrl, 'Motif principal'),
          _f(_triageLevelCtrl, 'Niveau de triage'),
          _f(_consciousnessCtrl, 'Niveau de conscience'),
          _f(_bloodPressureCtrl, 'Tension artérielle'),
          _f(_spo2Ctrl, 'SpO2 (%)', keyboard: true),
          _f(_emergencyProceduresCtrl, 'Procédures d\'urgence', multi: true),
          _f(_emergencyTreatmentCtrl, 'Traitement d\'urgence', multi: true),
          _f(_stabilizationCtrl, 'Diagnostic de stabilisation'),
          _f(_prognosisCtrl, 'Pronostic initial'),
          _f(_outcomeCtrl, 'Issue'),
        ]);
      case 'FOLLOW_UP':
        return _Section(title: 'Suivi', children: [
          _f(_followUpReasonCtrl, 'Raison du suivi'),
          _f(_evolutionCtrl, 'Évolution', multi: true),
          _f(_currentSymptomsCtrl, 'Symptômes actuels'),
          _f(_examFindingsCtrl, 'Constats de l\'examen', multi: true),
          _f(_woundHealingCtrl, 'Cicatrisation'),
          _f(_clinicalStatusCtrl, 'Statut clinique'),
          _f(_treatmentAdjustmentCtrl, 'Ajustement du traitement', multi: true),
        ]);
      case 'GROOMING':
        return _Section(title: 'Toilettage', children: [
          _f(_coatConditionCtrl, 'État du pelage'),
          _f(_skinConditionCtrl, 'État de la peau'),
          SwitchListTile(
            title: const Text('Bain donné'),
            value: _bathGiven,
            onChanged: (v) => setState(() => _bathGiven = v),
          ),
          _f(_shampooCtrl, 'Shampoing utilisé'),
          _f(_haircutCtrl, 'Type de coupe'),
          SwitchListTile(
            title: const Text('Coupe des griffes'),
            value: _nailTrimming,
            onChanged: (v) => setState(() => _nailTrimming = v),
          ),
          _f(_behaviorCtrl, 'Comportement'),
          _f(_groomingFreqCtrl, 'Fréquence recommandée'),
          _f(_homeCareCtrl, 'Instructions à domicile', multi: true),
        ]);
      case 'RADIOLOGY':
        return _Section(title: 'Radiologie', children: [
          _f(_examTypeCtrl, 'Type d\'examen'),
          _f(_anatomicalRegionCtrl, 'Région anatomique'),
          _f(_radiologyIndicationCtrl, 'Indication'),
          _f(_numViewsCtrl, 'Nombre de clichés', keyboard: true),
          _f(_projectionsCtrl, 'Projections'),
          SwitchListTile(
            title: const Text('Sédation utilisée'),
            value: _sedationUsed,
            onChanged: (v) => setState(() => _sedationUsed = v),
          ),
          _f(_normalStructuresCtrl, 'Structures normales', multi: true),
          _f(_abnormalitiesCtrl, 'Anomalies détectées', multi: true),
          _f(_radioDiagnosisCtrl, 'Diagnostic radiologique', multi: true),
          _f(_certaintyLevelCtrl, 'Niveau de certitude'),
          _f(_recommendationsCtrl, 'Recommandations', multi: true),
        ]);
      case 'ANALYSIS':
        return _Section(title: 'Analyse biologique', children: [
          _f(_analysisTypeCtrl, 'Type d\'analyse'),
          _f(_sampleTypeCtrl, 'Type d\'échantillon'),
          _f(_sampleSiteCtrl, 'Site de prélèvement'),
          _f(_labNameCtrl, 'Laboratoire'),
          SwitchListTile(
            title: const Text('Animal à jeun'),
            value: _fasting,
            onChanged: (v) => setState(() => _fasting = v),
          ),
          _f(_biologicalConclusionCtrl, 'Conclusion biologique', multi: true),
        ]);
      case 'OTHER':
        return _Section(title: 'Autre acte', children: [
          _f(_customTypeCtrl, 'Type personnalisé'),
          _f(_otherReasonCtrl, 'Raison'),
          _f(_proceduresPerformedCtrl, 'Procédures effectuées', multi: true),
          _f(_observationsCtrl, 'Observations', multi: true),
        ]);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _f(TextEditingController c, String label, {bool keyboard = false, bool multi = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppTextField(
        label: label,
        hint: label,
        controller: c,
        keyboardType: keyboard ? TextInputType.number : TextInputType.text,
        maxLines: multi ? 3 : 1,
      ),
    );
  }

  // Tronc commun
  Widget _CommonSection() {
    return _Section(title: 'Tronc commun', children: [
      Row(
        children: [
          Expanded(child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppTextField(label: 'Poids (kg)', hint: 'Poids', controller: _weightCtrl, keyboardType: TextInputType.number),
          )),
          const SizedBox(width: 12),
          Expanded(child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppTextField(label: 'Temp. (°C)', hint: 'Température', controller: _temperatureCtrl, keyboardType: TextInputType.number),
          )),
        ],
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AppTextField(label: 'Notes', hint: 'Notes globales', controller: _notesCtrl, maxLines: 3),
      ),
    ]);
  }

  Widget _BillingSection({required TextEditingController billingCtrl}) {
    return _Section(title: 'Facturation', children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 0),
        child: AppTextField(
          label: 'Tarif HT (FCFA)',
          hint: 'Montant à facturer',
          controller: billingCtrl,
          keyboardType: TextInputType.number,
        ),
      ),
    ]);
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
