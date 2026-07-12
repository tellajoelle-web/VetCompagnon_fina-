/// Provider de gestion des notifications et campagnes.
///
/// Gère :
/// - Liste des notifications in-app
/// - Marquage lu (individuel / global)
/// - Campagnes (création + liste)
/// - Compteur de notifications non lues
library;

import 'package:flutter/foundation.dart';

import '../core/errors/failures.dart';
import '../core/utils/result.dart';
import '../data/models/api_response_model.dart';
import '../data/models/notification_model.dart';
import '../data/repositories/notification_repository.dart';

enum ViewState { initial, loading, success, error }

/// Provider de gestion des notifications.
class NotificationProvider extends ChangeNotifier {
  final NotificationRepository _repository;

  NotificationProvider({required NotificationRepository repository})
      : _repository = repository;

  // =========================================================================
  // État — Notifications
  // =========================================================================

  ViewState _listState = ViewState.initial;
  ViewState get listState => _listState;

  List<NotificationModel> _notifications = [];
  List<NotificationModel> get notifications => _notifications;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  Failure? _listFailure;
  Failure? get listFailure => _listFailure;

  // =========================================================================
  // État — Campagnes
  // =========================================================================

  ViewState _campaignsState = ViewState.initial;
  ViewState get campaignsState => _campaignsState;

  List<CampaignModel> _campaigns = [];
  List<CampaignModel> get campaigns => _campaigns;

  PaginationMeta? _campaignsPagination;
  PaginationMeta? get campaignsPagination => _campaignsPagination;

  int _campaignsCurrentPage = 1;
  int get campaignsCurrentPage => _campaignsCurrentPage;

  Failure? _campaignsFailure;
  Failure? get campaignsFailure => _campaignsFailure;

  // =========================================================================
  // État — Actions
  // =========================================================================

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  Failure? _actionFailure;
  Failure? get actionFailure => _actionFailure;

  // =========================================================================
  // Notifications — Liste
  // =========================================================================

  Future<void> loadNotifications() async {
    _listState = ViewState.loading;
    _listFailure = null;
    notifyListeners();

    final result = await _repository.listNotifications();

    await result.fold(
      onSuccess: (response) {
        _notifications = response.notifications;
        _unreadCount = response.unreadCount;
        _listState = ViewState.success;
      },
      onError: (failure) {
        _listFailure = failure;
        _listState = ViewState.error;
      },
    );

    notifyListeners();
  }

  // =========================================================================
  // Notifications — Marquer comme lue
  // =========================================================================

  Future<bool> markAsRead(String id) async {
    final result = await _repository.markAsRead(id);

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        final index = _notifications.indexWhere((n) => n.id == id);
        if (index != -1) {
          _notifications[index] = _notifications[index].copyWith(isRead: true);
          if (_unreadCount > 0) {
            _unreadCount--;
          }
        }
        success = true;
      },
      onError: (_) {},
    );

    notifyListeners();
    return success;
  }

  Future<bool> markAllAsRead() async {
    final result = await _repository.markAllAsRead();

    bool success = false;
    await result.fold(
      onSuccess: (_) {
        _notifications = _notifications
            .map((n) => n.copyWith(isRead: true))
            .toList();
        _unreadCount = 0;
        success = true;
      },
      onError: (_) {},
    );

    notifyListeners();
    return success;
  }

  // =========================================================================
  // Campagnes — Liste paginée
  // =========================================================================

  Future<void> loadCampaigns({
    String? startDate,
    String? endDate,
    int page = 1,
    bool refresh = false,
  }) async {
    if (_campaignsState == ViewState.loading && !refresh) return;

    _campaignsState = ViewState.loading;
    _campaignsFailure = null;
    _campaignsCurrentPage = page;
    notifyListeners();

    final result = await _repository.listCampaigns(
      startDate: startDate,
      endDate: endDate,
      page: page,
    );

    await result.fold(
      onSuccess: (response) {
        if (page == 1) {
          _campaigns = response.data;
        } else {
          _campaigns = [..._campaigns, ...response.data];
        }
        _campaignsPagination = response.pagination;
        _campaignsState = ViewState.success;
      },
      onError: (failure) {
        _campaignsFailure = failure;
        _campaignsState = ViewState.error;
      },
    );

    notifyListeners();
  }

  Future<void> loadMoreCampaigns({
    String? startDate,
    String? endDate,
  }) async {
    if (_campaignsPagination == null || !_campaignsPagination!.hasMore) return;
    if (_campaignsState == ViewState.loading) return;

    await loadCampaigns(
      startDate: startDate,
      endDate: endDate,
      page: _campaignsCurrentPage + 1,
    );
  }

  // =========================================================================
  // Campagnes — Créer
  // =========================================================================

  Future<CampaignModel?> createCampaign(CampaignFormData data) async {
    _isSubmitting = true;
    _actionFailure = null;
    notifyListeners();

    CampaignModel? created;
    final result = await _repository.createCampaign(data);

    await result.fold(
      onSuccess: (campaign) {
        created = campaign;
        _campaigns = [campaign, ..._campaigns];
      },
      onError: (failure) {
        _actionFailure = failure;
      },
    );

    _isSubmitting = false;
    notifyListeners();
    return created;
  }

  // =========================================================================
  // Helpers
  // =========================================================================

  void clearActionFailure() {
    _actionFailure = null;
    notifyListeners();
  }
}