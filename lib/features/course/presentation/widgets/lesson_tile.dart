import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/duration_formatter.dart';
import '../../domain/entities/lesson.dart';

class LessonTile extends StatelessWidget {
  const LessonTile({
    super.key,
    required this.lesson,
    required this.onTap,
    this.selected = false,
  });

  final Lesson lesson;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selected: selected,
      onTap: onTap,
      leading: CircleAvatar(radius: 16, child: Text('${lesson.order}')),
      title: Text(lesson.title),
      subtitle: Text(formatDuration(lesson.duration)),
      trailing: Icon(selected ? Icons.equalizer : Icons.play_circle_outline),
    );
  }
}