/// Validation helpers for the Settings overlay (Step 12).
abstract final class SettingsValidation {
  static const int userNameMaxLength = 50;
  static const int maxContacts = 3;
  static const int phoneMinDigits = 10;
  static const int phoneMaxDigits = 15;
  static const int pinMinLength = 4;
  static const int pinMaxLength = 6;

  static String digitsOnly(String value) => value.replaceAll(RegExp(r'\D'), '');

  static String? userName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Your name is required.';
    if (trimmed.length > userNameMaxLength) {
      return 'Name must be $userNameMaxLength characters or fewer.';
    }
    return null;
  }

  static String? contactName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Contact name is required.';
    return null;
  }

  static String? phone(String? value) {
    final digits = digitsOnly(value ?? '');
    if (digits.isEmpty) return 'Phone number is required.';
    if (digits.length < phoneMinDigits || digits.length > phoneMaxDigits) {
      return 'Phone must be $phoneMinDigits–$phoneMaxDigits digits.';
    }
    if (!RegExp(r'^\d+$').hasMatch(digits)) {
      return 'Phone must contain numbers only.';
    }
    return null;
  }

  static String? pinOptional(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return 'PIN must contain numbers only.';
    }
    if (trimmed.length < pinMinLength || trimmed.length > pinMaxLength) {
      return 'PIN must be $pinMinLength–$pinMaxLength digits.';
    }
    return null;
  }

  static String? pinConfirm({required String pin, required String confirm}) {
    if (pin.isEmpty && confirm.isEmpty) return null;
    if (pin != confirm) return 'PINs do not match.';
    return null;
  }
}
