/// Rapport médical d'un acte médical (formulaire dynamique).
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../providers/medical_provider.dart';
import '../../../shared/feedback/snackbars.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../data/models/medical_record_model.dart';

class MedicalReportScreen extends StatefulWidget {
  final String actId;
  final String actType; // Ex: CONSULTATION, VACCINATION, SURGERY...

  const MedicalReportScreen({super.key, required this.actId, required this.actType});

  @override
  State<MedicalReportScreen> createState() => _MedicalReportScreenState();
}

class _MedicalReportScreenState extends State<MedicalReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _tempController = TextEditingController();
  final _notesController = TextEditingController();
  final _priceController = TextEditingController();
  final _taxController = TextEditingController(text: '20');

  // Champs spécifiques CONSULTATION
  final _complaintController = TextEditingController();
  final _diagnosisController = TextEditingController();

  // Champs spécifiques VACCINATION
  String? _vaccineName;
  DateTime? _nextVaccinationDate;

  bool _isSubmitting = false;

  @override
  void dispose() {
    _weightController.dispose();
    _tempController.dispose();
    _notesController.dispose();
    _priceController.dispose();
    _complaintController.dispose();
    _diagnosisController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final reportData = <String, dynamic>{
      'weight': _tryParseDouble(_weightController.text),
      'temperature': _tryParseDouble(_tempController.text),
      'notes': _notesController.text.trim().isEmpty ? null : _notesController.text,
    };

    // Ajout des champs spécifiques selon le type d'acte
    if (widget.actType == 'CONSULTATION') {
      reportData['owner_complaint'] = _complaintController.text.trim();
      reportData['diagnosis'] = _diagnosisController.text.trim();
    } else if (widget.actType == 'VACCINATION') {
      reportData['vaccine_name'] = _vaccineName;
      if (_nextVaccinationDate != null) {
        reportData['next_vaccination_datetime'] = _nextVaccinationDate!.toIso8601String();
      }
    }

    final provider = context.read<MedicalProvider>();
    final response = await provider.submitMedicalActReport(
      actId: widget.actId,
      data: MedicalActReportFormData(
        weight: _tryParseDouble(_weightController.text),
        temperature: _tryParseDouble(_tempController.text),
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text,
        billingPrice: _tryParseDouble(_priceController.text),
        billingTaxRate: _tryParseDouble(_taxController.text),
        reportData: reportData,
        nextVaccinationDatetime: _nextVaccinationDate?.toIso8601String(),
      ),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (response != null) {
      AppSnackbars.success(context, 'Rapport enregistré avec succès');
      context.pop();
    } else if (provider.actionFailure != null) {
      AppSnackbars.error(context, provider.actionFailure!.message);
    }
  }

  double? _tryParseDouble(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return double.tryParse(value.trim());
  }

  Future<void> _pickNextVaccinationDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null) {
        setState(() {
          _nextVaccinationDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text('Rapport: ${_formatActType(widget.actType)}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSection(context, 'Constantes vitales', [
              AppTextField(
                controller: _weightController,
                label: 'Poids (kg)',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _tempController,
                label: 'Température (°C)',
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ]),
            const SizedBox(height: 16),

            if (widget.actType == 'CONSULTATION') ...[
              _buildSection(context, 'Consultation', [
                AppTextField(controller: _complaintController, label: 'Motif du propriétaire'),
                const SizedBox(height: 16),
                AppTextField(controller: _diagnosisController, label: 'Diagnostic', maxLines: 3),
              ]),
              const SizedBox(height: 16),
            ],

            if (widget.actType == 'VACCINATION') ...[
              _buildSection(context, 'Vaccination', [
                DropdownButtonFormField<String>(
                  value: _vaccineName,
                  decoration: const InputDecoration(labelText: 'Vaccin', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'RABIES', child: Text('Rage')),
                    DropdownMenuItem(value: 'CHPPi', child: Text('CHPPi (Chiens)')),
                    DropdownMenuItem(value: 'TYRC', child: Text('TyRC (Chats)')),
                  ],
                  onChanged: (v) => setState(() => _vaccineName = v),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Prochain rappel'),
                  subtitle: Text(_nextVaccinationDate != null ? _formatDate(_nextVaccinationDate!) : 'Non défini'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _pickNextVaccinationDate,
                ),
              ]),
              const SizedBox(height: 16),
            ],

            _buildSection(context, 'Notes cliniques', [
              AppTextField(controller: _notesController, label: 'Observations / Recommandations', maxLines: 4),
            ]),
            const SizedBox(height: 16),

            _buildSection(context, 'Facturation', [
              Row(
                children: [
                  Expanded(child: AppTextField(controller: _priceController, label: 'Prix (FCFA)', keyboardType: TextInputType.number)),
                  const SizedBox(width: 12),
                  Expanded(child: AppTextField(controller: _taxController, label: 'TVA (%)', keyboardType: TextInputType.number)),
                ],
              ),
            ]),
            const SizedBox(height: 32),

            FilledButton.icon(
              onPressed: _isSubmitting ? null : _handleSubmit,
              icon: _isSubmitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.save),
              label: Text(_isSubmitting ? 'Enregistrement...' : 'Valider le rapport'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...children,
        ]),
      ),
    );
  }

  String _formatActType(String type) {
    switch (type) {
      case 'CONSULTATION': return 'Consultation';
      case 'VACCINATION': return 'Vaccination';
      case 'SURGERY': return 'Chirurgie';
      case 'EMERGENCY': return 'Urgence';
      case 'FOLLOW_UP': return 'Suivi';
      case 'GROOMING': return 'Toilettage';
      case 'RADIOLOGY': return 'Radiologie';
      case 'ANALYSIS': return 'Analyse';
      default: return type;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}