import '../entities/course.dart';

abstract interface class CourseRepository {
  Future<List<Course>> getCourses();
  Future<Course> getCourseDetail(String id);
}