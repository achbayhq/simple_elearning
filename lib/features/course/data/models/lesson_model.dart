import '../../domain/entities/lesson.dart';

class LessonModel extends Lesson {
  const LessonModel({
    required super.id,
    required super.title,
    required super.order,
    required super.durationSeconds,
    required super.videoUrl,
  });

  factory LessonModel.fromJson(Map<String, dynamic> json) => LessonModel(
        id: json['id'] as String,
        title: json['title'] as String,
        order: json['order'] as int,
        durationSeconds: json['durationSeconds'] as int,
        videoUrl: json['videoUrl'] as String,
      );
}