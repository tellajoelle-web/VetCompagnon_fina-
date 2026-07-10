import 'package:flutter/foundation.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/animal_model.dart';
import 'package:vetcompagnon/data/repositories/animal_repository.dart';

class AnimalProvider extends ChangeNotifier {
  final AnimalRepository _repo;
  AnimalProvider(this._repo);

  List<AnimalModel> _animals = [];
  bool _isLoading = false;
  String? _error;
  String _statusFilter = 'all';
  String _searchQuery = '';
  PaginationMeta? _pagination;
  int _currentPage = 1;

  List<AnimalModel> get animals => _animals;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;
  String get searchQuery => _searchQuery;
  PaginationMeta? get pagination => _pagination;
  bool get hasMore =>
      _pagination != null && _pagination!.currentPage < _pagination!.lastPage;

  Future<void> loadAnimals({bool reset = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    if (reset) {
      _currentPage = 1;
    }
    notifyListeners();

    try {
      final result = await _repo.getAnimals(
        status: _statusFilter != 'all' ? _statusFilter : null,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        page: _currentPage,
      );

      switch (result) {
        case Success(:final data):
          if (reset) {
            _animals = data.animals;
          } else {
            _animals = [..._animals, ...data.animals];
          }
          _pagination = data.pagination;
          _error = null;
        case Failure(:final message):
          _error = message;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadAnimals(reset: true);

  Future<void> loadMore() async {
    if (!hasMore || _isLoading) return;
    _currentPage += 1;
    await loadAnimals(reset: false);
  }

  void setStatusFilter(String status) {
    _statusFilter = status;
    notifyListeners();
    loadAnimals(reset: true);
  }

  void setSearchQuery(String q) {
    _searchQuery = q;
  }

  Future<void> applySearch() => loadAnimals(reset: true);

  Future<AnimalModel?> getAnimalDetail(String id) async {
    final result = await _repo.getAnimal(id);
    switch (result) {
      case Success(:final data):
        return data;
      case Failure(:final message):
        _error = message;
        notifyListeners();
        return null;
    }
  }

  Future<bool> createAnimal({
    required String name,
    required String speciesId,
    String? breedId,
    String? birthDate,
    required String sex,
    String? colorSigns,
    String? microchip,
    String? allergies,
    String? chronicDiseases,
    String? medicalNotes,
    String? ownerId,
    String? customSpecies,
    String? customBreed,
    String? photoPath,
  }) async {
    final result = await _repo.createAnimal(
      name: name,
      speciesId: speciesId,
      breedId: breedId,
      birthDate: birthDate,
      sex: sex,
      colorSigns: colorSigns,
      microchip: microchip,
      allergies: allergies,
      chronicDiseases: chronicDiseases,
      medicalNotes: medicalNotes,
      ownerId: ownerId,
      customSpecies: customSpecies,
      customBreed: customBreed,
      photoPath: photoPath,
    );
    switch (result) {
      case Success():
        await refresh();
        return true;
      case Failure(:final message):
        _error = message;
        notifyListeners();
        return false;
    }
  }

  Future<bool> updateAnimal(
    String id, {
    String? name,
    String? breedId,
    String? birthDate,
    String? sex,
    String? colorSigns,
    String? microchip,
    String? allergies,
    String? chronicDiseases,
    String? medicalNotes,
    String? customSpecies,
    String? customBreed,
    String? photoPath,
  }) async {
    final result = await _repo.updateAnimal(
      id,
      name: name,
      breedId: breedId,
      birthDate: birthDate,
      sex: sex,
      colorSigns: colorSigns,
      microchip: microchip,
      allergies: allergies,
      chronicDiseases: chronicDiseases,
      medicalNotes: medicalNotes,
      customSpecies: customSpecies,
      customBreed: customBreed,
      photoPath: photoPath,
    );
    switch (result) {
      case Success():
        await refresh();
        return true;
      case Failure(:final message):
        _error = message;
        notifyListeners();
        return false;
    }
  }

  Future<bool> archiveAnimal(String id, {String action = 'archive'}) async {
    final result = await _repo.archiveAnimal(id, action: action);
    switch (result) {
      case Success():
        await refresh();
        return true;
      case Failure(:final message):
        _error = message;
        notifyListeners();
        return false;
    }
  }

  Future<bool> recordWeight(
    String id, {
    required double weight,
    required String date,
  }) async {
    final result = await _repo.recordWeight(id, weight: weight, date: date);
    switch (result) {
      case Success():
        return true;
      case Failure(:final message):
        _error = message;
        notifyListeners();
        return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
