import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_elearning/core/theme/app_theme.dart';
import 'package:simple_elearning/features/course/presentation/providers/course_dependencies.dart';
import 'package:simple_elearning/features/course/presentation/widgets/course_thumbnail.dart';
import 'package:simple_elearning/main.dart';

import 'test_data.dart';

/// Membungkus [home] (atau seluruh [App] jika null) dengan repository palsu,
/// thumbnail dimatikan, dan auto-retry Riverpod 3 dinonaktifkan agar state
/// error langsung terlihat.
Widget buildTestApp({
  required FakeCourseRepository repository,
  Widget? home,
  double textScale = 1.0,
}) {
  return ProviderScope(
    retry: (retryCount, error) => null,
    overrides: [
      courseRepositoryProvider.overrideWithValue(repository),
      thumbnailEnabledProvider.overrideWithValue(false),
    ],
    child: home == null
        ? const App()
        : MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: home,
          ),
  );
}

/// Mengatur ukuran layar test (logical pixel); dikembalikan otomatis
/// setelah test selesai.
void setScreenSize(
  WidgetTester tester, {
  double width = 800,
  double height = 1600,
}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}
