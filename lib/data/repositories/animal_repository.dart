import 'package:dio/dio.dart';
import 'package:vetcompagnon/config/app_config.dart';
import 'package:vetcompagnon/core/constants/api_endpoints.dart';
import 'package:vetcompagnon/core/utils/result.dart';
import 'package:vetcompagnon/data/models/animal_model.dart';
import 'package:vetcompagnon/data/models/weight_record_model.dart';

class PaginationMeta {
  final int total;
  final int perPage;
  final int currentPage;
  final int lastPage;

  const PaginationMeta({
    required this.total,
    required this.perPage,
    required this.currentPage,
    required this.lastPage,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      total: _parseInt(json['total']) ?? 0,
      perPage: _parseInt(json['per_page'] ?? json['perPage']) ?? 0,
      currentPage:
          _parseInt(json['current_page'] ?? json['currentPage']) ?? 0,
      lastPage: _parseInt(json['last_page'] ?? json['lastPage']) ?? 0,
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }
}

class AnimalRepository {
  final Dio _dio;
  AnimalRepository(this._dio);

  String _url(String endpoint) =>
      '${AppConfig.baseUrl}${AppConfig.apiPrefix}$endpoint';

  String _resolve(String endpoint, String id) =>
      endpoint.replaceAll('{id}', id);

  /// GET /animals?status=&search=&per_page=&page=
  Future<Result<({List<AnimalModel> animals, PaginationMeta? pagination})>>
      getAnimals({
    String? status,
    String? search,
    int? perPage,
    int? page,
  }) async {
    try {
      final query = <String, dynamic>{};
      if (status != null && status.isNotEmpty) query['status'] = status;
      if (search != null && search.isNotEmpty) query['search'] = search;
      if (perPage != null) query['per_page'] = perPage;
      if (page != null) query['page'] = page;

      final response = await _dio.get(
        _url(ApiEndpoints.animals),
        queryParameters: query,
      );

      final dynamic root = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      final Map<String, dynamic> data =
          root is Map<String, dynamic> ? root : <String, dynamic>{};

      final animalsList = (data['animals'] as List<dynamic>? ?? [])
          .map((e) => AnimalModel.fromJson(e as Map<String, dynamic>))
          .toList();

      final pagination = data['pagination'] is Map<String, dynamic>
          ? PaginationMeta.fromJson(
              data['pagination'] as Map<String, dynamic>)
          : null;

      return Result.success((animals: animalsList, pagination: pagination));
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// GET /animals/{id}
  Future<Result<AnimalModel>> getAnimal(String id) async {
    try {
      final response =
          await _dio.get(_url(_resolve(ApiEndpoints.animalDetail, id)));
      final dynamic data = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      if (data is! Map<String, dynamic>) {
        return Result.failure('Réponse invalide reçue du serveur.');
      }
      return Result.success(AnimalModel.fromJson(data));
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /animals (multipart if photo, else JSON)
  Future<Result<AnimalModel>> createAnimal({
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
    try {
      final payload = <String, dynamic>{
        'name': name,
        'species_id': speciesId,
        'sex': sex,
        if (breedId != null) 'breed_id': breedId,
        if (birthDate != null) 'birth_date': birthDate,
        if (colorSigns != null) 'color_signs': colorSigns,
        if (microchip != null) 'microchip': microchip,
        if (allergies != null) 'allergies': allergies,
        if (chronicDiseases != null) 'chronic_diseases': chronicDiseases,
        if (medicalNotes != null) 'medical_notes': medicalNotes,
        if (ownerId != null) 'owner_id': ownerId,
        if (customSpecies != null) 'custom_species': customSpecies,
        if (customBreed != null) 'custom_breed': customBreed,
      };

      Response response;
      if (photoPath != null && photoPath.isNotEmpty) {
        final form = Map<String, dynamic>.from(payload);
        form['photo'] = await MultipartFile.fromFile(photoPath);
        response = await _dio.post(
          _url(ApiEndpoints.animals),
          data: FormData.fromMap(form),
        );
      } else {
        response = await _dio.post(
          _url(ApiEndpoints.animals),
          data: payload,
        );
      }

      final dynamic data = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      if (data is! Map<String, dynamic>) {
        return Result.failure('Réponse invalide reçue du serveur.');
      }
      return Result.success(AnimalModel.fromJson(data));
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// PATCH /animals/{id} (multipart with _method=PATCH if photo)
  Future<Result<AnimalModel>> updateAnimal(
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
    try {
      final payload = <String, dynamic>{
        if (name != null) 'name': name,
        if (breedId != null) 'breed_id': breedId,
        if (birthDate != null) 'birth_date': birthDate,
        if (sex != null) 'sex': sex,
        if (colorSigns != null) 'color_signs': colorSigns,
        if (microchip != null) 'microchip': microchip,
        if (allergies != null) 'allergies': allergies,
        if (chronicDiseases != null) 'chronic_diseases': chronicDiseases,
        if (medicalNotes != null) 'medical_notes': medicalNotes,
        if (customSpecies != null) 'custom_species': customSpecies,
        if (customBreed != null) 'custom_breed': customBreed,
      };

      final url = _url(_resolve(ApiEndpoints.animalDetail, id));

      Response response;
      if (photoPath != null && photoPath.isNotEmpty) {
        final form = Map<String, dynamic>.from(payload);
        form['photo'] = await MultipartFile.fromFile(photoPath);
        form['_method'] = 'PATCH';
        response = await _dio.post(url, data: FormData.fromMap(form));
      } else {
        response = await _dio.patch(url, data: payload);
      }

      final dynamic data = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      if (data is! Map<String, dynamic>) {
        return Result.failure('Réponse invalide reçue du serveur.');
      }
      return Result.success(AnimalModel.fromJson(data));
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// DELETE /animals/{id}?action=archive|deceased
  Future<Result<void>> archiveAnimal(String id,
      {String action = 'archive'}) async {
    try {
      await _dio.delete(
        _url(_resolve(ApiEndpoints.animalDetail, id)),
        queryParameters: {'action': action},
      );
      return Result.success(null);
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// POST /animals/{id}/weight
  Future<Result<Map<String, dynamic>>> recordWeight(
    String id, {
    required double weight,
    required String date,
  }) async {
    try {
      final response = await _dio.post(
        _url(_resolve(ApiEndpoints.animalWeight, id)),
        data: {'weight': weight, 'date': date},
      );
      final dynamic data = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      if (data is Map<String, dynamic>) {
        return Result.success(data);
      }
      return Result.success(<String, dynamic>{});
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// GET /animals/{id}/weight/history?from=&to=
  Future<
      Result<
          ({
            String animalId,
            String animalName,
            double? currentWeight,
            List<WeightRecord> records
          })>> getWeightHistory(String id,
      {String? from, String? to}) async {
    try {
      final query = <String, dynamic>{};
      if (from != null && from.isNotEmpty) query['from'] = from;
      if (to != null && to.isNotEmpty) query['to'] = to;

      final response = await _dio.get(
        _url(_resolve(ApiEndpoints.animalWeightHistory, id)),
        queryParameters: query,
      );

      final dynamic root = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      final Map<String, dynamic> data =
          root is Map<String, dynamic> ? root : <String, dynamic>{};

      final records = (data['records'] as List<dynamic>? ?? [])
          .map((e) => WeightRecord.fromJson(e as Map<String, dynamic>))
          .toList();

      return Result.success((
        animalId: data['animal_id']?.toString() ??
            data['animalId']?.toString() ??
            id,
        animalName: data['animal_name']?.toString() ??
            data['animalName']?.toString() ??
            '',
        currentWeight: _parseDouble(data['current_weight']),
        records: records,
      ));
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  /// GET /animals/{id}/medical-records (summary)
  Future<Result<Map<String, dynamic>>> getMedicalRecords(String id) async {
    try {
      final response = await _dio.get(
        _url(_resolve(ApiEndpoints.animalMedicalRecords, id)),
      );
      final dynamic data = response.data is Map<String, dynamic>
          ? response.data['data']
          : null;
      if (data is Map<String, dynamic>) {
        return Result.success(data);
      }
      return Result.success(<String, dynamic>{});
    } on DioException catch (e) {
      return Result.failure(_extractMessage(e), e.response?.statusCode);
    } catch (e) {
      return Result.failure(e.toString());
    }
  }

  String _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['message'] is String) {
        return data['message'] as String;
      }
      if (data['errors'] is Map) {
        final errors = data['errors'] as Map;
        for (final value in errors.values) {
          if (value is List && value.isNotEmpty) {
            return value.first.toString();
          }
          if (value is String) return value;
        }
      }
    }
    return e.message ?? 'Une erreur est survenue';
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
