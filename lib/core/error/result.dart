import 'package:quiz_master/core/error/app_failure.dart';

sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;

  bool get isFailure => this is FailureResult<T>;

  T? get dataOrNull {
    return switch (this) {
      Success<T>(data: final data) => data,
      FailureResult<T>() => null,
    };
  }

  AppFailure? get failureOrNull {
    return switch (this) {
      Success<T>() => null,
      FailureResult<T>(failure: final failure) => failure,
    };
  }

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(AppFailure failure) onFailure,
  }) {
    return switch (this) {
      Success<T>(data: final data) => onSuccess(data),
      FailureResult<T>(failure: final failure) => onFailure(failure),
    };
  }

  Result<R> map<R>(R Function(T data) transform) {
    return switch (this) {
      Success<T>(data: final data) => Success<R>(transform(data)),
      FailureResult<T>(failure: final failure) => FailureResult<R>(failure),
    };
  }
}

final class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);
}

final class FailureResult<T> extends Result<T> {
  final AppFailure failure;

  const FailureResult(this.failure);
}

typedef VoidResult = Result<void>;
