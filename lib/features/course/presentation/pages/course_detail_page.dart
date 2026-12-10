import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../../domain/entities/course.dart';
import '../providers/course_provider.dart';
import '../widgets/course_thumbnail.dart';
import '../widgets/lesson_tile.dart';
import '../widgets/mock_scenario_menu.dart';

class CourseDetailPage extends ConsumerWidget {
  const CourseDetailPage({super.key, required this.courseId});
  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseDetailProvider(courseId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Course'),
        actions: [if (kDebugMode) const MockScenarioMenu()],
      ),
      body: AsyncValueView(
        value: course,
        loadingMessage: 'Memuat detail course...',
        onRetry: () => ref.invalidate(courseDetailProvider(courseId)),
        data: (course) => _CourseDetailContent(course: course),
      ),
    );
  }
}

class _CourseDetailContent extends StatelessWidget {
  const _CourseDetailContent({required this.course});
  final Course course;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: CourseThumbnail(url: course.thumbnailUrl),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(course.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Instruktur: ${course.instructor}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(course.description, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Daftar Lesson (${course.lessons.length})',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (course.lessons.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: EmptyView(
                  message: 'Belum ada lesson untuk course ini.',
                  icon: Icons.video_library_outlined,
                ),
              )
            else
              for (final lesson in course.lessons)
                LessonTile(
                  lesson: lesson,
                  onTap: () => context.pushNamed(
                    AppRoutes.lessonPlayer,
                    pathParameters: {
                      'courseId': course.id,
                      'lessonId': lesson.id,
                    },
                  ),
                ),
          ],
        ),
      ),
    );
  }
}