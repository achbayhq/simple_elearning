import 'package:equatable/equatable.dart';

import 'lesson.dart';

class Course extends Equatable {
  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.instructor,
    required this.lessonCount,
    this.lessons = const [],
  });

  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String instructor;
  final int lessonCount;

  /// Kosong pada respons list; terisi pada respons detail.
  final List<Lesson> lessons;

  @override
  List<Object?> get props =>
      [id, title, description, thumbnailUrl, instructor, lessonCount, lessons];
}