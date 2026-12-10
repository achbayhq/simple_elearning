import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_elearning/core/error/failure.dart';
import 'package:simple_elearning/features/course/presentation/providers/course_dependencies.dart';
import 'package:simple_elearning/features/course/presentation/providers/course_provider.dart';

import '../../../helper/test_data.dart';

ProviderContainer _makeContainer(FakeCourseRepository repository) {
  final container = ProviderContainer(
    retry: (retryCount, error) => null,
    overrides: [courseRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  group('courseListProvider', () {
    test('memuat daftar course', () async {
      final container = _makeContainer(
        FakeCourseRepository(courses: [courseDart, courseFlutter]),
      );
      container.listen(courseListProvider, (previous, next) {});

      final result = await container.read(courseListProvider.future);

      expect(result, [courseDart, courseFlutter]);
    });

    test('error repository menjadi AsyncError dengan Failure asli', () async {
      final container = _makeContainer(
        FakeCourseRepository()..listError = const NetworkFailure(),
      );
      container.listen(courseListProvider, (previous, next) {});

      await expectLater(
        container.read(courseListProvider.future),
        throwsA(isA<NetworkFailure>()),
      );
      expect(container.read(courseListProvider).hasError, isTrue);
    });

    test('invalidate memanggil repository lagi', () async {
      final repository = FakeCourseRepository(courses: [courseDart]);
      final container = _makeContainer(repository);
      container.listen(courseListProvider, (previous, next) {});

      await container.read(courseListProvider.future);
      container.invalidate(courseListProvider);
      await container.read(courseListProvider.future);

      expect(repository.listCalls, 2);
    });
  });

  group('courseDetailProvider', () {
    test('memuat detail course beserta lessons', () async {
      final container = _makeContainer(FakeCourseRepository(courses: [courseDart]));
      container.listen(courseDetailProvider('c1'), (previous, next) {});

      final course = await container.read(courseDetailProvider('c1').future);

      expect(course.title, 'Dasar Pemrograman Dart');
      expect(course.lessons.length, 2);
    });

    test('id tidak ada menghasilkan NotFoundFailure', () async {
      final container = _makeContainer(FakeCourseRepository(courses: [courseDart]));
      container.listen(courseDetailProvider('x'), (previous, next) {});

      await expectLater(
        container.read(courseDetailProvider('x').future),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}