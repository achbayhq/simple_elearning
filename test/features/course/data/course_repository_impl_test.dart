import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:simple_elearning/core/error/failure.dart';
import 'package:simple_elearning/features/course/data/datasources/course_datasource.dart';
import 'package:simple_elearning/features/course/data/repositories/course_repository_impl.dart';

import '../../../helper/test_data.dart';

class MockCourseDataSource extends Mock implements CourseDataSource {}

void main() {
  late MockCourseDataSource dataSource;
  late CourseRepositoryImpl repository;

  setUp(() {
    dataSource = MockCourseDataSource();
    repository = CourseRepositoryImpl(dataSource);
  });

  group('getCourses', () {
    test('mengembalikan data dari data source', () async {
      when(() => dataSource.fetchCourses())
          .thenAnswer((_) async => [courseDart]);

      expect(await repository.getCourses(), [courseDart]);
    });

    test('DioException connectionError dipetakan ke NetworkFailure', () async {
      when(() => dataSource.fetchCourses()).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/courses'),
          type: DioExceptionType.connectionError,
        ),
      );

      await expectLater(repository.getCourses(), throwsA(isA<NetworkFailure>()));
    });

    test('Failure dari data source tidak berubah tipe', () async {
      when(() => dataSource.fetchCourses()).thenThrow(const ServerFailure());

      await expectLater(repository.getCourses(), throwsA(isA<ServerFailure>()));
    });

    test('error tak dikenal dipetakan ke UnknownFailure', () async {
      when(() => dataSource.fetchCourses()).thenThrow(Exception('boom'));

      await expectLater(repository.getCourses(), throwsA(isA<UnknownFailure>()));
    });
  });

  group('getCourseDetail', () {
    test('mengembalikan data dari data source', () async {
      when(() => dataSource.fetchCourseDetail('c1'))
          .thenAnswer((_) async => courseDart);

      expect(await repository.getCourseDetail('c1'), courseDart);
    });

    test('FormatException dipetakan ke ParsingFailure', () async {
      when(() => dataSource.fetchCourseDetail('c1'))
          .thenThrow(const FormatException('rusak'));

      await expectLater(
        repository.getCourseDetail('c1'),
        throwsA(isA<ParsingFailure>()),
      );
    });
  });
}