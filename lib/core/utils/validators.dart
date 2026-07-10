class Validators {
  Validators._(); // Prevent instantiation.

  // --- Email ---

  /// Returns an error message if [value] is not a valid e-mail, or `null` if
  /// it is valid / empty is allowed.
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'L\'email est requis.';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(value)) return 'Veuillez entrer un email valide.';
    return null;
  }

  // --- Password ---

  /// Enforces: at least 8 characters, one uppercase, one digit.
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Le mot de passe est requis.';
    if (value.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caract\u00e8res.';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Le mot de passe doit contenir au moins une majuscule.';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Le mot de passe doit contenir au moins un chiffre.';
    }
    return null;
  }

  // --- Required field ---

  /// Generic required-field check. Uses [fieldName] in the error message.
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName est requis(e).';
    }
    return null;
  }

  // --- Phone ---

  /// Accepts digits, spaces, dashes, plus sign; 8-15 characters total.
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Le num\u00e9ro de t\u00e9l\u00e9phone est requis.';
    final regex = RegExp(r'^[\d\s\-\+]{8,15}$');
    if (!regex.hasMatch(value)) {
      return 'Veuillez entrer un num\u00e9ro de t\u00e9l\u00e9phone valide.';
    }
    return null;
  }

  // --- Code (OTP / verification code) ---

  /// Expects exactly 6 digits.
  static String? validateCode(String? value) {
    if (value == null || value.isEmpty) return 'Le code est requis.';
    final regex = RegExp(r'^\d{6}$');
    if (!regex.hasMatch(value)) {
      return 'Le code doit contenir exactement 6 chiffres.';
    }
    return null;
  }

  // --- PIN ---

  /// Expects exactly 4-6 digits.
  static String? validatePin(String? value) {
    if (value == null || value.isEmpty) return 'Le PIN est requis.';
    final regex = RegExp(r'^\d{4,6}$');
    if (!regex.hasMatch(value)) {
      return 'Le PIN doit contenir entre 4 et 6 chiffres.';
    }
    return null;
  }
}
