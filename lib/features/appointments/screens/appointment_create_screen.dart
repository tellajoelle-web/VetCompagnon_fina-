/// Formulaire de création de rendez-vous.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/models/appointment_model.dart';
import '../../../providers/animal_provider.dart';
import '../../../providers/appointment_provider.dart';
import '../../../shared/feedback/snackbars.dart';

class AppointmentCreateScreen extends StatefulWidget {
  const AppointmentCreateScreen({super.key});

  @override
  State<AppointmentCreateScreen> createState() => _AppointmentCreateScreenState();
}

class _AppointmentCreateScreenState extends State<AppointmentCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _motifController = TextEditingController();
  final _dateController = TextEditingController();

  String? _selectedAnimalId;
  String _selectedType = 'CONSULTATION';
  DateTime _selectedDate = DateTime.now().add(const Duration(hours: 1));

  final List<String> _types = [
    'CONSULTATION',
    'VACCINATION',
    'SURGERY',
    'EMERGENCY',
    'FOLLOW_UP',
    'GROOMING',
    'RADIOLOGY',
    'ANALYSIS',
    'OTHER',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnimalProvider>().loadAnimals();
    });
  }

  @override
  void dispose() {
    _motifController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );
    if (time == null || !mounted) return;

    setState(() {
      _selectedDate = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _dateController.text = _formatDateTime(_selectedDate);
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAnimalId == null) {
      AppSnackbars.warning(context, 'Veuillez sélectionner un animal');
      return;
    }

    final provider = context.read<AppointmentProvider>();
    final data = AppointmentFormData(
      animalId: _selectedAnimalId!,
      date: _selectedDate.toIso8601String(),
      motif: _motifController.text.trim(),
      type: _selectedType,
    );

    final success = await provider.createAppointment(data);

    if (!mounted) return;

    if (success) {
      AppSnackbars.success(context, 'Rendez-vous créé avec succès');
      context.pop();
    } else if (provider.actionFailure != null) {
      AppSnackbars.error(context, provider.actionFailure!.message);
    }
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final animalProvider = context.watch<AnimalProvider>();
    final appointmentProvider = context.watch<AppointmentProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau rendez-vous'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Animal
            DropdownButtonFormField<String>(
              value: _selectedAnimalId,
              decoration: const InputDecoration(
                labelText: 'Animal *',
                prefixIcon: Icon(Icons.pets),
              ),
              items: animalProvider.animals
                  .map((a) => DropdownMenuItem(
                value: a.id,
                child: Text(a.name),
              ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedAnimalId = v),
              validator: (v) => v == null ? 'Animal requis' : null,
            ),
            const SizedBox(height: 16),

            // Type
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Type de RDV *',
                prefixIcon: Icon(Icons.category),
              ),
              items: _types
                  .map((t) => DropdownMenuItem(
                value: t,
                child: Text(_formatType(t)),
              ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedType = v ?? 'CONSULTATION'),
            ),
            const SizedBox(height: 16),

            // Date/Heure
            TextFormField(
              controller: _dateController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Date et heure *',
                prefixIcon: const Icon(Icons.calendar_today),
                suffixIcon: const Icon(Icons.edit),
              ),
              onTap: _pickDateTime,
              validator: (v) => v == null || v.isEmpty ? 'Date requise' : null,
            ),
            const SizedBox(height: 16),

            // Motif
            TextFormField(
              controller: _motifController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Motif *',
                prefixIcon: Icon(Icons.notes),
                hintText: 'Raison du rendez-vous...',
              ),
              validator: (v) => v == null || v.isEmpty ? 'Motif requis' : null,
            ),
            const SizedBox(height: 32),

            // Submit
            FilledButton.icon(
              onPressed: appointmentProvider.isSubmitting ? null : _handleSubmit,
              icon: appointmentProvider.isSubmitting
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.save),
              label: Text(
                appointmentProvider.isSubmitting
                    ? 'Création...'
                    : 'Créer le rendez-vous',
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatType(String type) {
    switch (type) {
      case 'CONSULTATION':
        return 'Consultation';
      case 'VACCINATION':
        return 'Vaccination';
      case 'SURGERY':
        return 'Chirurgie';
      case 'EMERGENCY':
        return 'Urgence';
      case 'FOLLOW_UP':
        return 'Suivi';
      case 'GROOMING':
        return 'Toilettage';
      case 'RADIOLOGY':
        return 'Radiologie';
      case 'ANALYSIS':
        return 'Analyse';
      case 'OTHER':
        return 'Autre';
      default:
        return type;
    }
  }
}