import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_elearning/core/error/error_mapper.dart';
import 'package:simple_elearning/core/error/failure.dart';

DioException _dioError(DioExceptionType type, {int? statusCode}) {
  final options = RequestOptions(path: '/courses');
  return DioException(
    requestOptions: options,
    type: type,
    response: statusCode == null
        ? null
        : Response<dynamic>(requestOptions: options, statusCode: statusCode),
  );
}

void main() {
  group('mapToFailure', () {
    test('Failure dikembalikan apa adanya', () {
      const failure = NetworkFailure();
      expect(identical(mapToFailure(failure), failure), isTrue);
    });

    test('timeout dan connectionError menjadi NetworkFailure', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ]) {
        expect(mapToFailure(_dioError(type)), isA<NetworkFailure>());
      }
    });

    test('badResponse 404 menjadi NotFoundFailure', () {
      final error = _dioError(DioExceptionType.badResponse, statusCode: 404);
      expect(mapToFailure(error), isA<NotFoundFailure>());
    });

    test('badResponse selain 404 menjadi ServerFailure dengan kode status', () {
      final error = _dioError(DioExceptionType.badResponse, statusCode: 500);
      final failure = mapToFailure(error);

      expect(failure, isA<ServerFailure>());
      expect(failure.message, contains('500'));
    });

    test('FormatException menjadi ParsingFailure', () {
      expect(mapToFailure(const FormatException('rusak')), isA<ParsingFailure>());
    });

    test('error lain menjadi UnknownFailure', () {
      expect(mapToFailure(Exception('boom')), isA<UnknownFailure>());
    });
  });

  test('errorMessage mengembalikan pesan Failure', () {
    expect(errorMessage(const NetworkFailure()), const NetworkFailure().message);
  });
}