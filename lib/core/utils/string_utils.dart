extension NullableStringX on String? {
  bool get isNullOrBlank {
    return this == null || this!.trim().isEmpty;
  }

  bool get isNotNullOrBlank => !isNullOrBlank;

  String get orEmpty => this ?? '';

  String? get trimmedOrNull {
    final value = this?.trim();

    if (value == null || value.isEmpty) {
      return null;
    }

    return value;
  }
}

extension StringX on String {
  String get capitalised {
    final value = trim();

    if (value.isEmpty) {
      return value;
    }

    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  String ellipsis(int maximumLength) {
    if (maximumLength <= 0) {
      return '';
    }

    if (length <= maximumLength) {
      return this;
    }

    if (maximumLength == 1) {
      return '…';
    }

    return '${substring(0, maximumLength - 1)}…';
  }
}
