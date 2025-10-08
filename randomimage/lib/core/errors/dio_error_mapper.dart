import 'package:dio/dio.dart';
import 'package:randomimage/core/errors/failure.dart';

Failure mapDioError(DioException e) {
  final code = e.response?.statusCode;
  final msg = e.message;
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return NetworkFailure(statusCode: code, message: 'Network timeout');
    case DioExceptionType.badResponse:
      if (code != null && code >= 500) {
        return ServerFailure(message: 'Server error ($code)');
      }
      return NetworkFailure(statusCode: code, message: 'Bad response ($code)');
    case DioExceptionType.connectionError:
      return NetworkFailure(statusCode: code, message: 'Connection error');
    case DioExceptionType.cancel:
      return NetworkFailure(statusCode: code, message: 'Request cancelled');
    case DioExceptionType.unknown:
    default:
      return NetworkFailure(statusCode: code, message: msg);
  }
}
