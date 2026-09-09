extension IterableX<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;

    if (!iterator.moveNext()) {
      return null;
    }

    return iterator.current;
  }

  T? firstWhereOrNull(bool Function(T element) predicate) {
    for (final element in this) {
      if (predicate(element)) {
        return element;
      }
    }

    return null;
  }

  List<T> distinctBy<K>(K Function(T element) selector) {
    final seen = <K>{};
    final result = <T>[];

    for (final element in this) {
      if (seen.add(selector(element))) {
        result.add(element);
      }
    }

    return result;
  }
}
