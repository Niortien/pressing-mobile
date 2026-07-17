abstract final class AppValidators {
  /// Accepte les numéros ivoiriens saisis en local (07/05/01/...) ou déjà en E.164.
  static final RegExp _ciLocalPhone = RegExp(r'^0[0-9]{9}$');
  static final RegExp _ciE164Phone = RegExp(r'^\+225[0-9]{10}$');

  static bool isValidCiPhone(String input) {
    final trimmed = input.trim().replaceAll(' ', '');
    return _ciLocalPhone.hasMatch(trimmed) || _ciE164Phone.hasMatch(trimmed);
  }

  /// Normalise un numéro local ivoirien (10 chiffres) vers le format E.164 `+225XXXXXXXXXX`.
  static String toE164(String input) {
    final trimmed = input.trim().replaceAll(' ', '');
    if (_ciE164Phone.hasMatch(trimmed)) return trimmed;
    if (_ciLocalPhone.hasMatch(trimmed)) return '+225$trimmed';
    return trimmed;
  }

  static final RegExp _email = RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$');

  static bool isValidEmail(String input) => _email.hasMatch(input.trim());

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Numéro de téléphone requis';
    if (!isValidCiPhone(value)) return 'Numéro invalide (ex: 07 07 12 34 56)';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email requis';
    if (!isValidEmail(value)) return 'Email invalide';
    return null;
  }

  static String? required(String? value, {String message = 'Champ requis'}) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Mot de passe requis';
    if (value.length < 6) return '6 caractères minimum';
    return null;
  }
}
