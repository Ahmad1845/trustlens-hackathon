class CnicValidator {
  static final RegExp _cnicRegExp = RegExp(r'^\d{5}-\d{7}-\d{1}$');

  static bool isValid(String cnic) {
    return _cnicRegExp.hasMatch(cnic);
  }

  static String? validate(String? value) {
    if (value == null || value.isEmpty) {
      return 'CNIC is required';
    }
    if (!isValid(value)) {
      return 'Format must be XXXXX-XXXXXXX-X';
    }
    return null;
  }
}
