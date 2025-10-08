import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:randomimage/core/errors/dio_error_mapper.dart';
import 'package:randomimage/core/errors/failure.dart';

DioException _dioEx({
  DioExceptionType type = DioExceptionType.unknown,
  int? code,
}) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  type: type,
  response:
      code == null
          ? null
          : Response(
            requestOptions: RequestOptions(path: '/x'),
            statusCode: code,
          ),
);

void main() {
  group('mapDioError', () {
    test('timeout → NetworkFailure', () {
      final f = mapDioError(_dioEx(type: DioExceptionType.connectionTimeout));
      expect(f, isA<NetworkFailure>());
    });

    test('500 → ServerFailure', () {
      final f = mapDioError(
        _dioEx(type: DioExceptionType.badResponse, code: 500),
      );
      expect(f, isA<ServerFailure>());
    });

    test('404 → NetworkFailure bad response', () {
      final f = mapDioError(
        _dioEx(type: DioExceptionType.badResponse, code: 404),
      );
      expect(f, isA<NetworkFailure>());
    });

    test('cancel → NetworkFailure', () {
      final f = mapDioError(_dioEx(type: DioExceptionType.cancel));
      expect(f, isA<NetworkFailure>());
    });
  });
}
