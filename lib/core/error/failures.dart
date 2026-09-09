export 'app_failure.dart';

import 'package:quiz_master/core/error/app_failure.dart';

@Deprecated(
  'Use an appropriate AppFailure subtype such as '
  'ValidationFailure, StorageFailure, or ServerFailure.',
)
final class QuizFailure extends AppFailure {
  const QuizFailure(String message, {super.cause, super.stackTrace})
    : super(type: FailureType.unknown, message: message);
}
