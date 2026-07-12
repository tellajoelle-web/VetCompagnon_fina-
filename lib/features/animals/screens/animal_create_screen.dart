/// Formulaire de création d'un animal.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/models/animal_model.dart';
import '../../../providers/animal_provider.dart';
import '../../../shared/feedback/snackbars.dart';

class AnimalCreateScreen extends StatefulWidget {
  const AnimalCreateScreen({super.key});

  @override
  State<AnimalCreateScreen> createState() => _AnimalCreateScreenState();
}

class _AnimalCreateScreenState extends State<AnimalCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _colorController = TextEditingController();
  final _microchipController = TextEditingController();
  final _allergiesController = TextEditingController();

  String? _selectedSpeciesId;
  String? _selectedBreedId;
  String _selectedSex = 'MALE';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnimalProvider>().loadSpecies();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _colorController.dispose();
    _microchipController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSpeciesId == null) {
      AppSnackbars.warning(context, 'Veuillez sélectionner une espèce');
      return;
    }

    final provider = context.read<AnimalProvider>();
    final data = AnimalFormData(
      name: _nameController.text.trim(),
      speciesId: _selectedSpeciesId!,
      breedId: _selectedBreedId,
      birthDate: _birthDateController.text.isEmpty ? null : _birthDateController.text,
      sex: _selectedSex,
      colorSigns: _colorController.text.isEmpty ? null : _colorController.text,
      microchip: _microchipController.text.isEmpty ? null : _microchipController.text,
      allergies: _allergiesController.text.isEmpty ? null : _allergiesController.text,
    );

    final success = await provider.createAnimal(data);

    if (!mounted) return;

    if (success) {
      AppSnackbars.success(context, 'Animal créé avec succès');
      context.pop();
    } else {
      AppSnackbars.error(context, 'Erreur lors de la création');
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnimalProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvel animal'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Nom
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom *',
                prefixIcon: Icon(Icons.pets),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Nom requis' : null,
            ),
            const SizedBox(height: 16),

            // Espèce
            DropdownButtonFormField<String>(
              value: _selectedSpeciesId,
              decoration: const InputDecoration(
                labelText: 'Espèce *',
                prefixIcon: Icon(Icons.category),
              ),
              items: provider.species
                  .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  _selectedSpeciesId = v;
                  _selectedBreedId = null;
                });
                if (v != null) provider.loadBreeds(v);
              },
              validator: (v) => v == null ? 'Espèce requise' : null,
            ),
            const SizedBox(height: 16),

            // Race
            if (_selectedSpeciesId != null)
              DropdownButtonFormField<String>(
                value: _selectedBreedId,
                decoration: const InputDecoration(
                  labelText: 'Race',
                  prefixIcon: Icon(Icons.pets),
                ),
                items: provider.getBreedsForSpecies(_selectedSpeciesId!)
                    .map((b) => DropdownMenuItem(value: b.id, child: Text(b.name)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedBreedId = v),
              ),
            const SizedBox(height: 16),

            // Sexe
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'MALE', label: Text('Mâle'), icon: Icon(Icons.male)),
                ButtonSegment(value: 'FEMALE', label: Text('Femelle'), icon: Icon(Icons.female)),
                ButtonSegment(value: 'UNKNOWN', label: Text('Inconnu')),
              ],
              selected: {_selectedSex},
              onSelectionChanged: (v) => setState(() => _selectedSex = v.first),
            ),
            const SizedBox(height: 16),

            // Date de naissance
            TextFormField(
              controller: _birthDateController,
              decoration: const InputDecoration(
                labelText: 'Date de naissance',
                prefixIcon: Icon(Icons.cake),
                hintText: 'YYYY-MM-DD',
              ),
              keyboardType: TextInputType.datetime,
            ),
            const SizedBox(height: 16),

            // Couleur
            TextFormField(
              controller: _colorController,
              decoration: const InputDecoration(
                labelText: 'Signes distinctifs',
                prefixIcon: Icon(Icons.palette),
              ),
            ),
            const SizedBox(height: 16),

            // Puce
            TextFormField(
              controller: _microchipController,
              decoration: const InputDecoration(
                labelText: 'Numéro de puce',
                prefixIcon: Icon(Icons.tag),
              ),
            ),
            const SizedBox(height: 16),

            // Allergies
            TextFormField(
              controller: _allergiesController,
              decoration: const InputDecoration(
                labelText: 'Allergies',
                prefixIcon: Icon(Icons.warning_amber),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 32),

            // Bouton
            FilledButton.icon(
              onPressed: provider.isSubmitting ? null : _handleSave,
              icon: provider.isSubmitting
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
                  : const Icon(Icons.save),
              label: Text(provider.isSubmitting ? 'Enregistrement...' : 'Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }
}