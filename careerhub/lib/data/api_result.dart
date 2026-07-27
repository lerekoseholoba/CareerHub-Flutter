/// Represents the outcome of an API call: either a [Success] with data,
/// or a [Failure] with an error message and optional status code.
sealed class ApiResult<T> {
  const ApiResult();
}

/// A successful API result carrying the response [data].
class Success<T> extends ApiResult<T> {
  final T data;

  const Success(this.data);
}

/// A failed API result carrying an error [message] and optional
/// [statusCode] from the response.
class Failure<T> extends ApiResult<T> {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});
}