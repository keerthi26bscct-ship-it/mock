abstract final class AppValidators {
  static String? requiredText(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  static String? phoneNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Phone number is required.';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length < 3 || digitsOnly.length > 15) {
      return 'Enter a valid phone or helpline number.';
    }
    return null;
  }

  static String? checklistTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter an item name.';
    }
    if (trimmed.length < 3) {
      return 'Item name must be at least 3 characters.';
    }
    return null;
  }
}
