/// Provider de gestion des animaux.
///
/// Gère :
/// - Liste paginée des animaux
/// - Détail d'un animal
/// - CRUD (create/update/archive)
/// - Pesées et historique
library;

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/utils/result.dart';
import '../data/models/animal_model.dart';
import '../data/models/api_response_model.dart';
import '../data/models/weight_record_model.dart';
import '../data/repositories/animal_repository.dart';
import '../data/repositories/dictionary_repository.dart';

/// États possibles du provider.
enum ViewState { initial, loading, success, error }

/// Provider de gestion des animaux.
class AnimalProvider extends ChangeNotifier {
  final AnimalRepository _animalRepository;
  final DictionaryRepository _dictionaryRepository;

  AnimalProvider({
    required AnimalRepository animalRepository,
    required DictionaryRepository dictionaryRepository,
  })  : _animalRepository = animalRepository,
        _dictionaryRepository = dictionaryRepository;

  // =========================================================================
  // État — Liste
  // =========================================================================

  ViewState _listState = ViewState.initial;
  ViewState get listState => _listState;

  List<AnimalModel> _animals = [];
  List<AnimalModel> get animals => _animals;

  PaginationMeta? _pagination;
  PaginationMeta? get pagination => _pagination;

  Failure? _listFailure;
  Failure? get listFailure => _listFailure;

  int _currentPage = 1;
  int get currentPage => _currentPage;

  // =========================================================================
  // État — Détail
  // =========================================================================

  ViewState _detailState = ViewState.initial;
  ViewState get detailState => _detailState;

  AnimalModel? _currentAnimal;
  AnimalModel? get currentAnimal => _currentAnimal;

  Failure? _detailFailure;
  Failure? get detailFailure => _detailFailure;

  // =========================================================================
  // État — Dictionnaires
  // =========================================================================

  List<SpeciesModel> _species = [];
  List<SpeciesModel> get species => _species;

  Map<String, List<BreedModel>> _breedsBySpecies = {};
  List<BreedModel> getBreedsForSpecies(String speciesId) =>
      _breedsBySpecies[speciesId] ?? [];

  // =========================================================================
  // État — Pesées
  // =========================================================================

  WeightHistoryModel? _weightHistory;
  WeightHistoryModel? get weightHistory => _weightHistory;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  // =========================================================================
  // Liste des animaux
  // =========================================================================

  Future<void> loadAnimals({
    String? status,
    String? search,
    int page = 1,
    bool refresh = false,
  }) async {
    if (_listState == ViewState.loading && !refresh) return;

    _listState = ViewState.loading;
    _listFailure = null;
    _currentPage = page;
    notifyListeners();

    final result = await _animalRepository.listAnimals(
      status: status,
      search: search,
      page: page,
    );

    await result.fold(
      onSuccess: (response) {
        if (page == 1) {
          _animals = response.data;
        } else {
          _animals = [..._animals, ...response.data];
        }
        _pagination = response.pagination;
        _listState = ViewState.success;
      },
      onError: (failure) {
        _listFailure = failure;
        _listState = ViewState.error;
      },
    );

    notifyListeners();
  }

  Future<void> loadMoreAnimals({String? status, String? search}) async {
    if (_pagination == null || !_pagination!.hasMore) return;
    if (_listState == ViewState.loading) return;

    await loadAnimals(
      status: status,
      search: search,
      page: _currentPage + 1,
    );
  }

  // =========================================================================
  // Détail
  // =========================================================================

  Future<void> loadAnimalDetail(String id) async {
    _detailState = ViewState.loading;
    _detailFailure = null;
    notifyListeners();

    final result = await _animalRepository.getAnimal(id);

    await result.fold(
      onSuccess: (animal) {
        _currentAnimal = animal;
        _detailState = ViewState.success;
      },
      onError: (failure) {
        _detailFailure = failure;
        _detailState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // CRUD
  // =========================================================================

  Future<bool> createAnimal(AnimalFormData data) async {
    _isSubmitting = true;
    notifyListeners();

    final result = await _animalRepository.createAnimal(data);

    bool success = false;
    await result.fold(
      onSuccess: (animal) {
        _animals = [animal, ..._animals];
        success = true;
      },
      onError: (_) {},
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  Future<bool> updateAnimal(String id, AnimalFormData data) async {
    _isSubmitting = true;
    notifyListeners();

    final result = await _animalRepository.updateAnimal(id, data);

    bool success = false;
    await result.fold(
      onSuccess: (animal) {
        final index = _animals.indexWhere((a) => a.id == id);
        if (index != -1) {
          _animals[index] = animal;
        }
        if (_currentAnimal?.id == id) {
          _currentAnimal = animal;
        }
        success = true;
      },
      onError: (_) {},
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  Future<bool> archiveAnimal(String id, {String action = 'archive'}) async {
    _isSubmitting = true;
    notifyListeners();

    final result = await _animalRepository.archiveAnimal(
      id: id,
      action: action,
    );

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        _animals.removeWhere((a) => a.id == id);
        if (_currentAnimal?.id == id) {
          _currentAnimal = null;
        }
        success = true;
      },
      onError: (_) {},
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  // =========================================================================
  // Pesées
  // =========================================================================

  Future<bool> recordWeight({
    required String animalId,
    required double weight,
    required String date,
  }) async {
    _isSubmitting = true;
    notifyListeners();

    final result = await _animalRepository.recordWeight(
      animalId: animalId,
      data: WeightRecordData(weight: weight, date: date),
    );

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        success = true;
        // Recharge l'historique après ajout
        loadWeightHistory(animalId);
      },
      onError: (_) {},
    );

    _isSubmitting = false;
    notifyListeners();
    return success;
  }

  Future<void> loadWeightHistory(
      String animalId, {
        String? from,
        String? to,
      }) async {
    final result = await _animalRepository.getWeightHistory(
      animalId,
      from: from,
      to: to,
    );

    await result.fold(
      onSuccess: (history) {
        _weightHistory = history;
      },
      onError: (_) {
        _weightHistory = null;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Dictionnaires
  // =========================================================================

  Future<void> loadSpecies() async {
    if (_species.isNotEmpty) return;

    final result = await _dictionaryRepository.getSpecies();
    await result.fold(
      onSuccess: (list) {
        _species = list;
      },
      onError: (_) {},
    );
    notifyListeners();
  }

  Future<void> loadBreeds(String speciesId) async {
    if (_breedsBySpecies.containsKey(speciesId)) return;

    final result = await _dictionaryRepository.getBreeds(speciesId);
    await result.fold(
      onSuccess: (list) {
        _breedsBySpecies[speciesId] = list;
      },
      onError: (_) {},
    );
    notifyListeners();
  }

  // =========================================================================
  // Helpers
  // =========================================================================

  void clearCurrentAnimal() {
    _currentAnimal = null;
    _detailState = ViewState.initial;
    _detailFailure = null;
    notifyListeners();
  }

  void clearList() {
    _animals = [];
    _pagination = null;
    _listState = ViewState.initial;
    _listFailure = null;
    notifyListeners();
  }
}