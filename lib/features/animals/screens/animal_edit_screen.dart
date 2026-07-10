import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/theme/app_colors.dart';
import 'package:vetcompagnon/core/theme/app_text_styles.dart';
import 'package:vetcompagnon/core/utils/date_utils.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/core/utils/validators.dart';
import 'package:vetcompagnon/data/models/animal_model.dart';
import 'package:vetcompagnon/data/repositories/dictionary_repository.dart';
import 'package:vetcompagnon/providers/animal_provider.dart';
import 'package:vetcompagnon/shared/feedback/snackbars.dart';
import 'package:vetcompagnon/shared/widgets/app_button.dart';
import 'package:vetcompagnon/shared/widgets/app_text_field.dart';

class AnimalEditScreen extends StatefulWidget {
  const AnimalEditScreen({super.key, required this.animalId});
  final String animalId;
  @override
  State<AnimalEditScreen> createState() => _AnimalEditScreenState();
}

class _AnimalEditScreenState extends State<AnimalEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _colorSignsController = TextEditingController();
  final _microchipController = TextEditingController();
  final _allergiesController = TextEditingController();
  final _chronicDiseasesController = TextEditingController();
  final _medicalNotesController = TextEditingController();

  Species? _species;
  List<Breed> _breedList = [];
  Breed? _selectedBreed;
  String? _initialBreedId;
  String _sex = 'UNKNOWN';
  String? _photoPath;
  String? _existingPhotoUrl;
  String? _birthDate;
  bool _isLoading = false;
  bool _loadingData = true;

  @override
  void initState() {
    super.initState();
    _loadAnimal();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _birthDateController.dispose();
    _colorSignsController.dispose();
    _microchipController.dispose();
    _allergiesController.dispose();
    _chronicDiseasesController.dispose();
    _medicalNotesController.dispose();
    super.dispose();
  }

  Future<void> _loadAnimal() async {
    final provider = context.read<AnimalProvider>();
    final animal = await provider.getAnimalDetail(widget.animalId);
    if (!mounted) return;
    if (animal == null) {
      setState(() => _loadingData = false);
      AppSnackbars.error(context, 'Animal introuvable');
      return;
    }
    _nameController.text = animal.name;
    _colorSignsController.text = animal.colorSigns ?? '';
    _microchipController.text = animal.microchip ?? '';
    _allergiesController.text = animal.allergies ?? '';
    _chronicDiseasesController.text = animal.chronicDiseases ?? '';
    _medicalNotesController.text = animal.medicalNotes ?? '';
    _sex = animal.sex;
    _existingPhotoUrl = animal.photoUrl;
    _photoPath = null;
    _birthDate = animal.birthDate;
    if (animal.birthDate != null) {
      final parsed = DateTime.tryParse(animal.birthDate!);
      if (parsed != null) {
        _birthDateController.text = AppDateUtils.formatDate(parsed);
      }
    }
    _species = animal.species;
    _initialBreedId = animal.breed?.id;
    setState(() => _loadingData = false);
    if (_species != null) {
      await _loadBreeds(_species!.id);
    }
  }

  Future<void> _loadBreeds(String speciesId) async {
    final repo = context.read<DictionaryRepository>();
    final result = await repo.getBreeds(speciesId);
    if (!mounted) return;
    setState(() {
      switch (result) {
        case Success(:final data):
          _breedList = data;
          if (_initialBreedId != null) {
            Breed? match;
            for (final b in _breedList) {
              if (b.id == _initialBreedId) {
                match = b;
                break;
              }
            }
            _selectedBreed = match;
          }
        case Failure():
          _breedList = [];
      }
    });
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _photoPath = image.path);
    }
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final iso = picked.toIso8601String().split('T')[0];
      setState(() {
        _birthDate = iso;
        _birthDateController.text = AppDateUtils.formatDate(picked);
      });
    }
  }

  String? _optional(String v) => v.trim().isEmpty ? null : v.trim();

  String _resolvePhotoUrl(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return url;
    }
    return '${AppConfig.r2BaseUrl}$url';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final provider = context.read<AnimalProvider>();
    final success = await provider.updateAnimal(
      widget.animalId,
      name: _nameController.text.trim(),
      breedId: _selectedBreed?.id,
      birthDate: _birthDate,
      sex: _sex,
      colorSigns: _optional(_colorSignsController.text),
      microchip: _optional(_microchipController.text),
      allergies: _optional(_allergiesController.text),
      chronicDiseases: _optional(_chronicDiseasesController.text),
      medicalNotes: _optional(_medicalNotesController.text),
      photoPath: _photoPath,
    );
    if (!mounted) return;
    setState(() => _isLoading = false);
    if (success) {
      AppSnackbars.success(context, 'Animal mis à jour avec succès');
      context.pop();
    } else {
      AppSnackbars.error(context, 'Erreur lors de la mise à jour');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingData) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifier l\'animal')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Modifier l\'animal')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: GestureDetector(
                  onTap: _pickPhoto,
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.outlineVariant,
                    backgroundImage: _photoPath != null
                        ? FileImage(File(_photoPath!))
                        : null,
                    child: _photoPath == null
                        ? (_existingPhotoUrl != null &&
                                _existingPhotoUrl!.isNotEmpty
                            ? ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: _resolvePhotoUrl(_existingPhotoUrl!),
                                  fit: BoxFit.cover,
                                  width: 96,
                                  height: 96,
                                  placeholder: (context, url) =>
                                      const CircularProgressIndicator(),
                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.camera_alt, size: 32),
                                ),
                              )
                            : const Icon(Icons.camera_alt, size: 32))
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              AppTextField(
                label: 'Nom',
                hint: 'Nom de l\'animal',
                controller: _nameController,
                validator: (v) => Validators.validateRequired(v, 'Nom'),
                prefixIcon: Icon(Icons.pets),
                maxLines: 1,
              ),
              const SizedBox(height: 16),
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Espèce',
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  _species?.name ?? '-',
                  style: AppTextStyles.bodyMedium
                      .copyWith(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<Breed>(
                value: _selectedBreed,
                decoration: const InputDecoration(
                  labelText: 'Race',
                  border: OutlineInputBorder(),
                ),
                items: _breedList
                    .map((b) => DropdownMenuItem(
                          value: b,
                          child: Text(b.name),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _selectedBreed = value),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _pickBirthDate,
                child: AbsorbPointer(
                  child: AppTextField(
                    label: 'Date de naissance',
                    hint: 'Sélectionner une date',
                    controller: _birthDateController,
                    validator: null,
                    prefixIcon: Icon(Icons.calendar_today),
                    maxLines: 1,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Sexe', style: AppTextStyles.labelLarge),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'MALE', label: Text('Mâle')),
                  ButtonSegment(value: 'FEMALE', label: Text('Femelle')),
                  ButtonSegment(value: 'UNKNOWN', label: Text('Inconnu')),
                ],
                selected: {_sex},
                onSelectionChanged: (set) => setState(() => _sex = set.first),
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Couleur / Signes',
                hint: 'Couleur et signes distinctifs',
                controller: _colorSignsController,
                validator: null,
                prefixIcon: Icon(Icons.palette),
                maxLines: 1,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Puce',
                hint: 'Numéro de puce',
                controller: _microchipController,
                validator: null,
                prefixIcon: Icon(Icons.qr_code),
                maxLines: 1,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Allergies',
                hint: 'Allergies connues',
                controller: _allergiesController,
                validator: null,
                prefixIcon: Icon(Icons.warning_amber),
                maxLines: 1,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Maladies chroniques',
                hint: 'Maladies chroniques',
                controller: _chronicDiseasesController,
                validator: null,
                prefixIcon: Icon(Icons.healing),
                maxLines: 1,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Notes médicales',
                hint: 'Notes médicales',
                controller: _medicalNotesController,
                validator: null,
                prefixIcon: Icon(Icons.notes),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              AppButton(
                text: 'Enregistrer',
                onPressed: _isLoading ? null : _submit,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
