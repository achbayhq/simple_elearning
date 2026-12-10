import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_view.dart';
import '../providers/course_provider.dart';
import '../widgets/course_card.dart';
import '../widgets/mock_scenario_menu.dart';

class CourseListPage extends ConsumerWidget {
  const CourseListPage({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(courseListProvider);
    try {
      await ref.read(courseListProvider.future);
    } catch (_) {
      // Error ditampilkan lewat state provider.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(courseListProvider);
    final textScale = MediaQuery.textScalerOf(context)
        .scale(1)
        .clamp(1.0, 1.4)
        .toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Course'),
        actions: [if (kDebugMode) const MockScenarioMenu()],
      ),
      body: AsyncValueView(
        value: courses,
        loadingMessage: 'Memuat course...',
        onRetry: () => ref.invalidate(courseListProvider),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyView(
              message: 'Belum ada course yang tersedia.',
              icon: Icons.school_outlined,
            );
          }

          return RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.md),
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 560,
                mainAxisExtent: 128 * textScale,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final course = items[index];
                return CourseCard(
                  course: course,
                  onTap: () => context.pushNamed(
                    AppRoutes.courseDetail,
                    pathParameters: {'courseId': course.id},
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
