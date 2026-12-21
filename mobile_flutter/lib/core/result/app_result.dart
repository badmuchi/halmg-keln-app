sealed class AppResult<T> {
  const AppResult();

  bool get isSuccess => this is Success<T>;

  R when<R>({
    required R Function(T data) success,
    required R Function(String message) failure,
  }) =>
      switch (this) {
        Success<T>(:final data) => success(data),
        Failure<T>(:final message) => failure(message),
      };
}

final class Success<T> extends AppResult<T> {
  const Success(this.data);
  final T data;
}

final class Failure<T> extends AppResult<T> {
  const Failure(this.message);
  final String message;
}