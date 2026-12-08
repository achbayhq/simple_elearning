import '../../domain/entities/course.dart';
import '../../domain/entities/lesson.dart';
import 'lesson_model.dart';

class CourseModel extends Course {
  const CourseModel({
    required super.id,
    required super.title,
    required super.description,
    required super.thumbnailUrl,
    required super.instructor,
    required super.lessonCount,
    super.lessons,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    final lessons = (json['lessons'] as List<dynamic>? ?? const [])
        .map((e) => LessonModel.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return CourseModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      thumbnailUrl: json['thumbnailUrl'] as String,
      instructor: json['instructor'] as String,
      lessonCount: json['lessonCount'] as int? ?? lessons.length,
      lessons: lessons,
    );
  }

  CourseModel copyWith({int? lessonCount, List<Lesson>? lessons}) => CourseModel(
        id: id,
        title: title,
        description: description,
        thumbnailUrl: thumbnailUrl,
        instructor: instructor,
        lessonCount: lessonCount ?? this.lessonCount,
        lessons: lessons ?? this.lessons,
      );
}