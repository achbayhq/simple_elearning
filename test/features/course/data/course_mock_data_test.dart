import 'package:flutter_test/flutter_test.dart';
import 'package:simple_elearning/core/error/failure.dart';
import 'package:simple_elearning/features/course/data/datasources/course_mock_datasource.dart';
import 'package:simple_elearning/features/course/data/datasources/mock_scenario.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var scenario = MockScenario.success;
  late CourseMockDataSource dataSource;

  setUp(() {
    scenario = MockScenario.success;
    dataSource = CourseMockDataSource(
      readScenario: () => scenario,
      delay: Duration.zero,
    );
  });

  group('fetchCourses', () {
    test('sukses: 4 course tanpa lessons tetapi dengan lessonCount', () async {
      final courses = await dataSource.fetchCourses();

      expect(courses.length, 4);
      expect(courses.every((c) => c.lessons.isEmpty), isTrue);
      expect(courses.every((c) => c.lessonCount == 3), isTrue);
    });

    test('empty: mengembalikan list kosong', () async {
      scenario = MockScenario.empty;
      expect(await dataSource.fetchCourses(), isEmpty);
    });

    test('error: melempar ServerFailure', () async {
      scenario = MockScenario.error;
      await expectLater(dataSource.fetchCourses(), throwsA(isA<ServerFailure>()));
    });

    test('offline: melempar NetworkFailure', () async {
      scenario = MockScenario.offline;
      await expectLater(dataSource.fetchCourses(), throwsA(isA<NetworkFailure>()));
    });
  });

  group('fetchCourseDetail', () {
    test('sukses: lessons terisi dan terurut', () async {
      final course = await dataSource.fetchCourseDetail('c1');

      expect(course.title, 'Dasar Pemrograman Dart');
      expect(course.lessons.length, 3);
      expect(course.lessons.map((l) => l.order), [1, 2, 3]);
    });

    test('id tidak dikenal: melempar NotFoundFailure', () async {
      await expectLater(
        dataSource.fetchCourseDetail('tidak-ada'),
        throwsA(isA<NotFoundFailure>()),
      );
    });

    test('empty: course tanpa lesson dan lessonCount 0', () async {
      scenario = MockScenario.empty;
      final course = await dataSource.fetchCourseDetail('c1');

      expect(course.lessons, isEmpty);
      expect(course.lessonCount, 0);
    });

    test('error dan offline melempar Failure yang sesuai', () async {
      scenario = MockScenario.error;
      await expectLater(
        dataSource.fetchCourseDetail('c1'),
        throwsA(isA<ServerFailure>()),
      );

      scenario = MockScenario.offline;
      await expectLater(
        dataSource.fetchCourseDetail('c1'),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });
}