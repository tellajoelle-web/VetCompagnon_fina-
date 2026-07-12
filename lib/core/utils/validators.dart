/// Validators réutilisables pour les formulaires de l'application.
///
/// Centralise toutes les validations pour garantir la cohérence
/// et éviter la duplication de code.
library;

/// Helper de validation des champs de formulaire.
class AppValidators {
  AppValidators._();

  // =========================================================================
  // Validators génériques
  // =========================================================================

  /// Valide qu'un champ est requis.
  static String? required(String? value, [String fieldName = 'Ce champ']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis';
    }
    return null;
  }

  /// Valide la longueur minimale.
  static String? Function(String?) minLength(
      int length, [
        String fieldName = 'Ce champ',
      ]) {
    return (String? value) {
      if (value != null && value.trim().length < length) {
        return '$fieldName doit contenir au moins $length caractères';
      }
      return null;
    };
  }

  /// Valide la longueur maximale.
  static String? Function(String?) maxLength(
      int length, [
        String fieldName = 'Ce champ',
      ]) {
    return (String? value) {
      if (value != null && value.trim().length > length) {
        return '$fieldName ne doit pas dépasser $length caractères';
      }
      return null;
    };
  }

  /// Combine plusieurs validators.
  static String? Function(String?) compose(
      List<String? Function(String?)> validators,
      ) {
    return (String? value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }

  // =========================================================================
  // Validators spécifiques
  // =========================================================================

  /// Valide un email.
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'L\'email est requis';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Format d\'email invalide';
    }
    return null;
  }

  /// Valide un mot de passe (min 6 caractères).
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le mot de passe est requis';
    }
    if (value.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères';
    }
    return null;
  }

  /// Valide la confirmation de mot de passe.
  static String? Function(String?) confirmPassword(String password) {
    return (String? value) {
      if (value != password) {
        return 'Les mots de passe ne correspondent pas';
      }
      return null;
    };
  }

  /// Valide un code PIN (4 chiffres).
  static String? pin(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le PIN est requis';
    }
    if (value.length != 4) {
      return 'Le PIN doit contenir 4 chiffres';
    }
    if (!RegExp(r'^\d{4}$').hasMatch(value)) {
      return 'Le PIN ne doit contenir que des chiffres';
    }
    return null;
  }

  /// Valide un code OTP (6 chiffres).
  static String? otp(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le code est requis';
    }
    if (value.length != 6) {
      return 'Le code doit contenir 6 chiffres';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      return 'Le code ne doit contenir que des chiffres';
    }
    return null;
  }

  /// Valide un numéro de téléphone.
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optionnel
    }
    final phoneRegex = RegExp(r'^\+?[0-9\s\-]{8,20}$');
    if (!phoneRegex.hasMatch(value.trim())) {
      return 'Numéro de téléphone invalide';
    }
    return null;
  }

  /// Valide un poids (nombre positif).
  static String? weight(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le poids est requis';
    }
    final weight = double.tryParse(value.trim());
    if (weight == null) {
      return 'Le poids doit être un nombre';
    }
    if (weight <= 0) {
      return 'Le poids doit être positif';
    }
    if (weight > 1000) {
      return 'Le poids semble trop élevé';
    }
    return null;
  }

  /// Valide une température (30-45°C).
  static String? temperature(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optionnel
    }
    final temp = double.tryParse(value.trim());
    if (temp == null) {
      return 'La température doit être un nombre';
    }
    if (temp < 30 || temp > 45) {
      return 'Température invalide (30-45°C)';
    }
    return null;
  }

  /// Valide un prix (nombre positif).
  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Le prix est requis';
    }
    final price = double.tryParse(value.trim());
    if (price == null) {
      return 'Le prix doit être un nombre';
    }
    if (price < 0) {
      return 'Le prix ne peut pas être négatif';
    }
    return null;
  }

  /// Valide une quantité (nombre positif).
  static String? quantity(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La quantité est requise';
    }
    final qty = double.tryParse(value.trim());
    if (qty == null) {
      return 'La quantité doit être un nombre';
    }
    if (qty <= 0) {
      return 'La quantité doit être positive';
    }
    return null;
  }

  /// Valide une date au format YYYY-MM-DD.
  static String? date(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La date est requise';
    }
    final dateRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
    if (!dateRegex.hasMatch(value.trim())) {
      return 'Format de date invalide (YYYY-MM-DD)';
    }
    final date = DateTime.tryParse(value.trim());
    if (date == null) {
      return 'Date invalide';
    }
    return null;
  }

  /// Valide qu'une date n'est pas dans le futur.
  static String? notFutureDate(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    final date = DateTime.tryParse(value.trim());
    if (date == null) {
      return 'Date invalide';
    }
    if (date.isAfter(DateTime.now())) {
      return 'La date ne peut pas être dans le futur';
    }
    return null;
  }

  /// Valide un code-barres (8-13 chiffres).
  static String? barcode(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optionnel
    }
    final barcodeRegex = RegExp(r'^\d{8,13}$');
    if (!barcodeRegex.hasMatch(value.trim())) {
      return 'Code-barres invalide (8-13 chiffres)';
    }
    return null;
  }

  /// Valide un nom (lettres, espaces, tirets).
  static String? name(String? value, [String fieldName = 'Le nom']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis';
    }
    if (value.trim().length < 2) {
      return '$fieldName doit contenir au moins 2 caractères';
    }
    return null;
  }
}