import '../../../../core/error/error_mapper.dart';
import '../../domain/entities/course.dart';
import '../../domain/repositories/course_repository.dart';
import '../datasources/course_datasource.dart';

class CourseRepositoryImpl implements CourseRepository {
  CourseRepositoryImpl(this._dataSource);
  final CourseDataSource _dataSource;

  @override
  Future<List<Course>> getCourses() async {
    try {
      return await _dataSource.fetchCourses();
    } catch (e, st) {
      Error.throwWithStackTrace(mapToFailure(e), st);
    }
  }

  @override
  Future<Course> getCourseDetail(String id) async {
    try {
      return await _dataSource.fetchCourseDetail(id);
    } catch (e, st) {
      Error.throwWithStackTrace(mapToFailure(e), st);
    }
  }
}