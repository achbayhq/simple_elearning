import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_elearning/core/error/failure.dart';
import 'package:simple_elearning/features/course/presentation/pages/course_detail_page.dart';
import 'package:simple_elearning/features/course/presentation/widgets/lesson_tile.dart';

import '../../../helper/test_app.dart';
import '../../../helper/test_data.dart';

void main() {
  testWidgets('menampilkan deskripsi dan daftar lesson dengan durasi', (
    tester,
  ) async {
    setScreenSize(tester);
    await tester.pumpWidget(
      buildTestApp(
        repository: FakeCourseRepository(courses: [courseDart]),
        home: const CourseDetailPage(courseId: 'c1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dasar Pemrograman Dart'), findsOneWidget);
    expect(find.text('Pelajari fondasi bahasa Dart.'), findsOneWidget);
    expect(find.text('Instruktur: Rina Wijaya'), findsOneWidget);
    expect(find.text('Daftar Lesson (2)'), findsOneWidget);
    expect(find.byType(LessonTile), findsNWidgets(2));
    expect(find.text('Pengenalan Dart dan Variabel'), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);
    expect(find.text('5:00'), findsOneWidget);
  });

  testWidgets('course tanpa lesson menampilkan state kosong', (tester) async {
    setScreenSize(tester);
    await tester.pumpWidget(
      buildTestApp(
        repository: FakeCourseRepository(courses: [courseFlutter]),
        home: const CourseDetailPage(courseId: 'c2'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada lesson untuk course ini.'), findsOneWidget);
    expect(find.byType(LessonTile), findsNothing);
  });

  testWidgets('error server menampilkan pesan dan tombol coba lagi', (
    tester,
  ) async {
    setScreenSize(tester);
    final repository = FakeCourseRepository(courses: [courseDart])
      ..detailError = const ServerFailure();

    await tester.pumpWidget(
      buildTestApp(
        repository: repository,
        home: const CourseDetailPage(courseId: 'c1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(const ServerFailure().message), findsOneWidget);

    repository.detailError = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.byType(LessonTile), findsNWidgets(2));
  });

  testWidgets('course tidak ditemukan menampilkan pesan NotFound', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        repository: FakeCourseRepository(courses: [courseDart]),
        home: const CourseDetailPage(courseId: 'tidak-ada'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(const NotFoundFailure().message), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsOneWidget);
  });
}
