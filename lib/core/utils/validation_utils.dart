abstract final class ValidationUtils {
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9.!#$%&'
    '*+/=?^_`{|}~-]+@'
    r'[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
    r'(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$',
  );

  static bool isValidEmail(String value) {
    return _emailPattern.hasMatch(value.trim());
  }

  static String? requiredField(
    String? value, {
    String fieldName = 'This field',
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }

    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredField(value, fieldName: 'Email');

    if (requiredError != null) {
      return requiredError;
    }

    if (!isValidEmail(value!)) {
      return 'Enter a valid email address.';
    }

    return null;
  }

  static String? password(String? value, {int minimumLength = 8}) {
    final requiredError = requiredField(value, fieldName: 'Password');

    if (requiredError != null) {
      return requiredError;
    }

    if (value!.length < minimumLength) {
      return 'Password must contain at least '
          '$minimumLength characters.';
    }

    return null;
  }

  const ValidationUtils._();
}
