import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/course_datasource.dart';
import '../../data/datasources/course_mock_datasource.dart';
import '../../data/datasources/mock_scenario.dart';
import '../../data/repositories/course_repository_impl.dart';
import '../../domain/repositories/course_repository.dart';
import '../../domain/usecases/get_course.dart';
import '../../domain/usecases/get_course_detail.dart';

class MockScenarioNotifier extends Notifier<MockScenario> {
  @override
  MockScenario build() => MockScenario.success;

  void set(MockScenario scenario) => state = scenario;
}

final mockScenarioProvider =
    NotifierProvider<MockScenarioNotifier, MockScenario>(
  MockScenarioNotifier.new,
);

/// Satu-satunya tempat yang diubah saat migrasi dari mock ke API asli:
///
/// import '../../data/datasources/course_remote_data_source.dart';
/// import '../../../../core/network/dio_client.dart';
/// import '../../../../core/network/connectivity_service.dart';
///
/// return CourseRemoteDataSource(
///   ref.watch(dioProvider),
///   ref.watch(connectivityServiceProvider),
/// );
final courseDataSourceProvider = Provider<CourseDataSource>((ref) {
  return CourseMockDataSource(
    readScenario: () => ref.read(mockScenarioProvider),
  );
});

final courseRepositoryProvider = Provider<CourseRepository>(
  (ref) => CourseRepositoryImpl(ref.watch(courseDataSourceProvider)),
);

final getCoursesProvider = Provider<GetCourses>(
  (ref) => GetCourses(ref.watch(courseRepositoryProvider)),
);

final getCourseDetailProvider = Provider<GetCourseDetail>(
  (ref) => GetCourseDetail(ref.watch(courseRepositoryProvider)),
);