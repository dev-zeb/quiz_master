abstract final class DurationUtils {
  static String percentage({
    required int value,
    required int total,
    int fractionDigits = 2,
  }) {
    if (total <= 0) {
      return 0.toStringAsFixed(fractionDigits);
    }

    final safeValue = value.clamp(0, total);
    final result = (safeValue / total) * 100;

    return result.toStringAsFixed(fractionDigits);
  }

  static String correctAnswerPercentage({
    required int correctAnswers,
    required int totalQuestions,
  }) {
    return percentage(value: correctAnswers, total: totalQuestions);
  }

  static String wrongAnswerPercentage({
    required int correctAnswers,
    required int totalQuestions,
  }) {
    final wrongAnswers = (totalQuestions - correctAnswers).clamp(
      0,
      totalQuestions,
    );

    return percentage(value: wrongAnswers, total: totalQuestions);
  }

  static ({String minutes, String seconds}) minuteSecondParts(
    int totalSeconds,
  ) {
    final safeSeconds = totalSeconds < 0 ? 0 : totalSeconds;

    final minutes = safeSeconds ~/ 60;
    final seconds = safeSeconds % 60;

    return (
      minutes: minutes.toString().padLeft(2, '0'),
      seconds: seconds.toString().padLeft(2, '0'),
    );
  }

  static String formatMinuteSecond(int totalSeconds) {
    final parts = minuteSecondParts(totalSeconds);

    return '${parts.minutes}:${parts.seconds}';
  }

  static String normaliseTimerText(String input) {
    final value = input.trim();

    if (value.isEmpty || value.toLowerCase() == 'time up!') {
      return '00:00';
    }

    final cleaned = value.replaceFirst(
      RegExp(r'^Text:\s*', caseSensitive: false),
      '',
    );

    final parts = cleaned.split(':');

    if (parts.length != 2 && parts.length != 3) {
      return '00:00';
    }

    final parsedParts = parts
        .map((part) => int.tryParse(part.trim()))
        .toList(growable: false);

    if (parsedParts.any((part) => part == null)) {
      return '00:00';
    }

    final values = parsedParts.cast<int>();

    final int hours;
    final int minutes;
    final int seconds;

    if (values.length == 3) {
      hours = values[0];
      minutes = values[1];
      seconds = values[2];
    } else {
      hours = 0;
      minutes = values[0];
      seconds = values[1];
    }

    if (hours < 0 || minutes < 0 || seconds < 0 || seconds >= 60) {
      return '00:00';
    }

    final totalMinutes = (hours * 60) + minutes;

    return '${totalMinutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  static String compact(Duration duration) {
    final totalMinutes = duration.inMinutes;

    if (totalMinutes < 1) {
      return '${duration.inSeconds}s';
    }

    if (totalMinutes < 60) {
      return '${totalMinutes}m';
    }

    final hours = totalMinutes ~/ 60;
    final remainingMinutes = totalMinutes % 60;

    if (remainingMinutes == 0) {
      return '${hours}h';
    }

    return '${hours}h ${remainingMinutes}m';
  }

  const DurationUtils._();
}

// Transitional top-level wrappers.
// Existing call sites continue compiling until they are migrated.

String getCorrectAnswerPercentage({
  required int correctAnswers,
  required int totalQuestions,
}) {
  return DurationUtils.correctAnswerPercentage(
    correctAnswers: correctAnswers,
    totalQuestions: totalQuestions,
  );
}

String getWrongAnswerPercentage({
  required int correctAnswers,
  required int totalQuestions,
}) {
  return DurationUtils.wrongAnswerPercentage(
    correctAnswers: correctAnswers,
    totalQuestions: totalQuestions,
  );
}

List<String> getMinutesAndSeconds(int timeInSeconds) {
  final parts = DurationUtils.minuteSecondParts(timeInSeconds);

  return <String>[parts.minutes, parts.seconds];
}

String convertToMinuteSecond(String input) {
  return DurationUtils.normaliseTimerText(input);
}
