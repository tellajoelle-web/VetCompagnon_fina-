import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/animal_model.dart';
import 'package:vetcompagnon/providers/animal_provider.dart';
import 'package:vetcompagnon/providers/appointment_provider.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';
import 'package:vetcompagnon/shared/widgets/app_button.dart';
import 'package:vetcompagnon/shared/widgets/app_text_field.dart';

class AppointmentCreateScreen extends StatefulWidget {
  const AppointmentCreateScreen({super.key});

  @override
  State<AppointmentCreateScreen> createState() => _AppointmentCreateScreenState();
}

class _AppointmentCreateScreenState extends State<AppointmentCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _motifCtrl = TextEditingController();
  final _animalProvider = AnimalProvider;
  String? _selectedAnimalId;
  DateTime? _selectedDateTime;
  String _selectedType = 'CONSULTATION';
  bool _isLoading = false;
  List<AnimalModel> _animals = [];

  final _types = [
    ('CONSULTATION', 'Consultation'),
    ('VACCINATION', 'Vaccination'),
    ('SURGERY', 'Chirurgie'),
    ('EMERGENCY', 'Urgence'),
    ('FOLLOW_UP', 'Suivi'),
    ('GROOMING', 'Toilettage'),
    ('RADIOLOGY', 'Radiologie'),
    ('ANALYSIS', 'Analyse'),
    ('OTHER', 'Autre'),
  ];

  @override
  void initState() {
    super.initState();
    _loadAnimals();
  }

  Future<void> _loadAnimals() async {
    final provider = context.read<AnimalProvider>();
    await provider.loadAnimals(reset: true);
    if (mounted) setState(() => _animals = provider.animals);
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null || !mounted) return;

    setState(() {
      _selectedDateTime = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAnimalId == null) {
      AppSnackbars.error(context, 'Veuillez sélectionner un animal');
      return;
    }
    if (_selectedDateTime == null) {
      AppSnackbars.error(context, 'Veuillez sélectionner une date');
      return;
    }

    setState(() => _isLoading = true);
    final provider = context.read<AppointmentProvider>();
    final ok = await provider.createAppointment(
      animalId: _selectedAnimalId!,
      date: _selectedDateTime!.toUtc().toIso8601String(),
      motif: _motifCtrl.text.trim(),
      type: _selectedType,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (ok) {
        AppSnackbars.success(context, 'Rendez-vous créé');
        context.pop();
      } else {
        AppSnackbars.error(context, provider.error ?? 'Erreur lors de la création');
      }
    }
  }

  @override
  void dispose() {
    _motifCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau rendez-vous')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Animal selector
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Animal',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.pets),
              ),
              value: _selectedAnimalId,
              items: _animals.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
              onChanged: (v) => setState(() => _selectedAnimalId = v),
            ),
            const SizedBox(height: 16),

            // Date/Time picker
            InkWell(
              onTap: _pickDateTime,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date et heure',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Text(
                  _selectedDateTime != null
                      ? AppDateUtils.formatDateTime(_selectedDateTime!)
                      : 'Sélectionner...',
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Type
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Type de rendez-vous',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.medical_services),
              ),
              value: _selectedType,
              items: _types.map((t) => DropdownMenuItem(value: t.$1, child: Text(t.$2))).toList(),
              onChanged: (v) => setState(() => _selectedType = v ?? 'CONSULTATION'),
            ),
            const SizedBox(height: 16),

            AppTextField(
              label: 'Motif',
              hint: 'Raison du rendez-vous',
              controller: _motifCtrl,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Le motif est requis' : null,
              maxLines: 2,
            ),
            const SizedBox(height: 24),

            AppButton(
              text: 'Créer le rendez-vous',
              onPressed: _submit,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
