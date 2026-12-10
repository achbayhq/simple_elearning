import 'package:material_ui/material_ui.dart';

class LessonPlayerPage extends StatelessWidget {
  const LessonPlayerPage({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lesson')),
      body: Center(
        child: Text('Player lesson $lessonId (course $courseId): dibuat di tahap 4'),
      ),
    );
  }
}