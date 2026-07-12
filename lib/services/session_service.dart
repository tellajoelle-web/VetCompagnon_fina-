/// Service de gestion de session utilisateur.
///
/// Fournit des informations sur l'état actuel de la session
/// et l'utilisateur connecté.
library;

import '../core/storage/storage_service.dart';

/// Service de gestion de session.
class SessionService {
  final StorageService _storage;

  SessionService({required StorageService storage}) : _storage = storage;

  /// Vérifie si l'utilisateur est connecté.
  bool isLoggedIn() => _storage.isLoggedIn();

  /// Vérifie si l'email est vérifié.
  bool isEmailVerified() => _storage.isEmailVerified();

  /// Vérifie si le setup est complété.
  bool isSetupCompleted() => _storage.isSetupCompleted();

  /// Vérifie si le PIN est configuré.
  bool isPinSet() => _storage.isPinSet();

  /// Récupère l'ID utilisateur.
  String? getUserId() => _storage.getUserId();

  /// Récupère le rôle utilisateur.
  String? getUserRole() => _storage.getUserRole();

  /// Récupère l'email utilisateur.
  String? getUserEmail() => _storage.getUserEmail();

  /// Récupère l'ID de la clinique.
  String? getClinicId() => _storage.getClinicId();

  /// Récupère l'ID du fournisseur.
  String? getSupplierId() => _storage.getSupplierId();

  /// Vérifie si l'utilisateur est un vétérinaire.
  bool isVet() => getUserRole() == 'VET';

  /// Vérifie si l'utilisateur est un superviseur.
  bool isSupervisor() => getUserRole() == 'SUPERVISOR';

  /// Vérifie si l'utilisateur est un vendeur.
  bool isSeller() => getUserRole() == 'SELLER';

  /// Vérifie si l'utilisateur est un fournisseur.
  bool isSupplier() => getUserRole() == 'SUPPLIER';

  /// Vérifie si l'utilisateur est un client.
  bool isClient() => getUserRole() == 'CLIENT';

  /// Vérifie si l'utilisateur est un super admin.
  bool isSuperAdmin() => getUserRole() == 'SUPER_ADMIN';

  /// Vérifie si l'utilisateur a accès aux modules financiers (PIN requis).
  bool requiresPin() {
    final role = getUserRole();
    return role == 'VET' ||
        role == 'SUPERVISOR' ||
        role == 'SELLER' ||
        role == 'SUPPLIER';
  }

  /// Vérifie si l'utilisateur peut gérer le staff.
  bool canManageStaff() => isVet();

  /// Vérifie si l'utilisateur peut gérer l'inventaire.
  bool canManageInventory() => isVet() || isSupervisor();

  /// Vérifie si l'utilisateur peut vendre.
  bool canSell() => isVet() || isSupervisor() || isSeller();
}