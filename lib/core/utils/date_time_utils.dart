import 'package:intl/intl.dart';

abstract final class DateTimeUtils {
  static String formatDate(DateTime value, {String pattern = 'dd MMM yyyy'}) {
    return DateFormat(pattern).format(value.toLocal());
  }

  static String formatDateTime(
    DateTime value, {
    String pattern = 'dd MMM yyyy, h:mm a',
  }) {
    return DateFormat(pattern).format(value.toLocal());
  }

  static String relativeTime(DateTime value, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final difference = current.difference(value.toLocal());

    if (difference.isNegative) {
      return 'Just now';
    }

    if (difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    }

    return formatDate(value);
  }

  const DateTimeUtils._();
}
