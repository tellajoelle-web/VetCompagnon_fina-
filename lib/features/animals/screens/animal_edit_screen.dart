/// Formulaire d'édition d'un animal.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/models/animal_model.dart';
import '../../../providers/animal_provider.dart';
import '../../../shared/feedback/snackbars.dart';

class AnimalEditScreen extends StatefulWidget {
  final String animalId;

  const AnimalEditScreen({super.key, required this.animalId});

  @override
  State<AnimalEditScreen> createState() => _AnimalEditScreenState();
}

class _AnimalEditScreenState extends State<AnimalEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _colorController = TextEditingController();
  final _microchipController = TextEditingController();
  final _allergiesController = TextEditingController();

  String? _selectedBreedId;
  String _selectedSex = 'MALE';
  bool _initialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _colorController.dispose();
    _microchipController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }

  void _initFromAnimal(AnimalProvider provider) {
    if (_initialized) return;
    final animal = provider.currentAnimal;
    if (animal == null) return;

    _initialized = true;
    _nameController.text = animal.name;
    _birthDateController.text = animal.birthDate ?? '';
    _colorController.text = animal.colorSigns ?? '';
    _microchipController.text = animal.microchip ?? '';
    _allergiesController.text = animal.allergies ?? '';
    _selectedSex = animal.sex;
    _selectedBreedId = animal.breed?.id;
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AnimalProvider>();
    final animal = provider.currentAnimal;
    if (animal == null) return;

    final data = AnimalFormData(
      name: _nameController.text.trim(),
      speciesId: animal.species?.id ?? '',
      breedId: _selectedBreedId,
      birthDate: _birthDateController.text.isEmpty ? null : _birthDateController.text,
      sex: _selectedSex,
      colorSigns: _colorController.text.isEmpty ? null : _colorController.text,
      microchip: _microchipController.text.isEmpty ? null : _microchipController.text,
      allergies: _allergiesController.text.isEmpty ? null : _allergiesController.text,
    );

    final success = await provider.updateAnimal(widget.animalId, data);

    if (!mounted) return;

    if (success) {
      AppSnackbars.success(context, 'Animal mis à jour');
      context.pop();
    } else {
      AppSnackbars.error(context, 'Erreur lors de la mise à jour');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnimalProvider>();
    _initFromAnimal(provider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier l\'animal'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nom *'),
              validator: (v) => v == null || v.isEmpty ? 'Nom requis' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _birthDateController,
              decoration: const InputDecoration(labelText: 'Date de naissance'),
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'MALE', label: Text('Mâle')),
                ButtonSegment(value: 'FEMALE', label: Text('Femelle')),
                ButtonSegment(value: 'UNKNOWN', label: Text('Inconnu')),
              ],
              selected: {_selectedSex},
              onSelectionChanged: (v) => setState(() => _selectedSex = v.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(labelText: 'Signes distinctifs'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _microchipController,
              decoration: const InputDecoration(labelText: 'Puce'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _allergiesController,
              decoration: const InputDecoration(labelText: 'Allergies'),
              maxLines: 2,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: provider.isSubmitting ? null : _handleSave,
              child: Text(provider.isSubmitting ? 'Enregistrement...' : 'Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}