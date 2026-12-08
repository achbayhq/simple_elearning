import 'package:equatable/equatable.dart';

class Lesson extends Equatable {
  const Lesson({
    required this.id,
    required this.title,
    required this.order,
    required this.durationSeconds,
    required this.videoUrl,
  });

  final String id;
  final String title;
  final int order;
  final int durationSeconds;
  final String videoUrl;

  Duration get duration => Duration(seconds: durationSeconds);

  @override
  List<Object?> get props => [id, title, order, durationSeconds, videoUrl];
}