import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/course.dart';
import 'course_dependencies.dart';

final courseListProvider = FutureProvider.autoDispose<List<Course>>(
  (ref) => ref.watch(getCoursesProvider).call(),
);

final courseDetailProvider =
    FutureProvider.autoDispose.family<Course, String>(
  (ref, courseId) => ref.watch(getCourseDetailProvider).call(courseId),
);