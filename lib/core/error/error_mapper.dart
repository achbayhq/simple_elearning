import 'package:dio/dio.dart';

import 'failure.dart';

/// Mengubah error mentah (Dio, parsing, dll.) menjadi [Failure].
/// Dipanggil di repository implementation agar domain/presentation tidak mengenal Dio.
Failure mapToFailure(Object error) {
  if (error is Failure) return error;

  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final code = error.response?.statusCode;
        if (code == 404) return const NotFoundFailure();
        return ServerFailure('Terjadi kesalahan pada server (kode $code).');
      default:
        return const UnknownFailure();
    }
  }

  if (error is FormatException || error is TypeError) {
    return const ParsingFailure();
  }

  return const UnknownFailure();
}

/// Pesan siap tampil untuk UI
String errorMessage(Object error) => mapToFailure(error).message;