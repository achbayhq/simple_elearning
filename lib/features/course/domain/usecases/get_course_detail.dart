import '../entities/course.dart';
import '../repositories/course_repository.dart';

class GetCourseDetail {
  const GetCourseDetail(this._repository);
  final CourseRepository _repository;

  Future<Course> call(String id) => _repository.getCourseDetail(id);
}