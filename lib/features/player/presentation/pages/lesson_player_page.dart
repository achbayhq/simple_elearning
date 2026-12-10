import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../../course/domain/entities/course.dart';
import '../../../course/domain/entities/lesson.dart';
import '../../../course/presentation/providers/course_provider.dart';
import '../../../course/presentation/widgets/lesson_tile.dart';
import '../providers/player_provider.dart';
import '../widgets/video_player_view.dart';

class LessonPlayerPage extends ConsumerStatefulWidget {
  const LessonPlayerPage({
    super.key,
    required this.courseId,
    required this.lessonId,
  });

  final String courseId;
  final String lessonId;

  @override
  ConsumerState<LessonPlayerPage> createState() => _LessonPlayerPageState();
}

class _LessonPlayerPageState extends ConsumerState<LessonPlayerPage> {
  late String _lessonId = widget.lessonId;

  Lesson? _findLesson(Course? course) =>
      course?.lessons.where((l) => l.id == _lessonId).firstOrNull;

  void _selectLesson(String id) {
    if (id != _lessonId) setState(() => _lessonId = id);
  }

  @override
  Widget build(BuildContext context) {
    final courseAsync = ref.watch(courseDetailProvider(widget.courseId));

    return Scaffold(
      appBar: AppBar(
        title: Text(_findLesson(courseAsync.value)?.title ?? 'Lesson'),
        actions: [
          IconButton(
            tooltip: 'Daftar course',
            icon: const Icon(Icons.home_outlined),
            onPressed: () => context.goNamed(AppRoutes.courses),
          ),
        ],
      ),
      body: AsyncValueView(
        value: courseAsync,
        loadingMessage: 'Memuat lesson...',
        onRetry: () => ref.invalidate(courseDetailProvider(widget.courseId)),
        data: (course) {
          final lesson = _findLesson(course);
          if (lesson == null) {
            return const EmptyView(
              message: 'Lesson tidak ditemukan.',
              icon: Icons.video_library_outlined,
            );
          }
          return _PlayerLayout(
            course: course,
            lesson: lesson,
            onSelectLesson: _selectLesson,
          );
        },
      ),
    );
  }
}

class _PlayerLayout extends ConsumerWidget {
  const _PlayerLayout({
    required this.course,
    required this.lesson,
    required this.onSelectLesson,
  });

  final Course course;
  final Lesson lesson;
  final ValueChanged<String> onSelectLesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(videoControllerProvider(lesson));

    final player = AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: VideoPlayerView(
          // GlobalObjectKey: state tetap sama saat layout berpindah
          // (portrait/landscape, fullscreen). Controller baru (lesson
          // diganti atau retry) otomatis menghasilkan key dan state baru.
          key: GlobalObjectKey(controller),
          controller: controller,
          onRetry: () => ref.invalidate(videoControllerProvider(lesson)),
        ),
      ),
    );

    final panel = _LessonPanel(
      course: course,
      lesson: lesson,
      onSelectLesson: onSelectLesson,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 720) {
          return Row(
            children: [
              Expanded(child: Center(child: player)),
              SizedBox(width: 360, child: panel),
            ],
          );
        }
        return Column(
          children: [
            player,
            Expanded(child: panel),
          ],
        );
      },
    );
  }
}

class _LessonPanel extends StatelessWidget {
  const _LessonPanel({
    required this.course,
    required this.lesson,
    required this.onSelectLesson,
  });

  final Course course;
  final Lesson lesson;
  final ValueChanged<String> onSelectLesson;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lesson.title, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${course.title} • Lesson ${lesson.order} dari ${course.lessons.length}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.builder(
            itemCount: course.lessons.length,
            itemBuilder: (context, index) {
              final item = course.lessons[index];
              return LessonTile(
                lesson: item,
                selected: item.id == lesson.id,
                onTap: () => onSelectLesson(item.id),
              );
            },
          ),
        ),
      ],
    );
  }
}