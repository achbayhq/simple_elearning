import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/course/presentation/pages/course_detail_page.dart';
import '../../features/course/presentation/pages/course_list_page.dart';
import '../../features/player/presentation/pages/lesson_player_page.dart';
import '../widgets/error_view.dart';
import 'app_routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/courses',
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Simple E-Learning')),
      body: const ErrorView(message: 'Halaman tidak ditemukan.'),
    ),
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/courses'),
      GoRoute(
        path: '/courses',
        name: AppRoutes.courses,
        builder: (context, state) => const CourseListPage(),
        routes: [
          GoRoute(
            path: ':courseId',
            name: AppRoutes.courseDetail,
            builder: (context, state) => CourseDetailPage(
              courseId: state.pathParameters['courseId']!,
            ),
            routes: [
              GoRoute(
                path: 'lessons/:lessonId',
                name: AppRoutes.lessonPlayer,
                builder: (context, state) => LessonPlayerPage(
                  courseId: state.pathParameters['courseId']!,
                  lessonId: state.pathParameters['lessonId']!,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(router.dispose);
  return router;
});