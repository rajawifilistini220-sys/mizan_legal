/// Form validation helpers with clear Arabic error messages.
abstract final class Validators {
  static String? requiredField(String? value, [String fieldName = 'هذا الحقل']) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال $fieldName';
    }
    return null;
  }
}
