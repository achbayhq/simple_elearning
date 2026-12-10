import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_elearning/core/error/failure.dart';
import 'package:simple_elearning/features/course/domain/entities/course.dart';
import 'package:simple_elearning/features/course/presentation/pages/course_list_page.dart';
import 'package:simple_elearning/features/course/presentation/widgets/course_card.dart';

import '../../../helper/test_app.dart';
import '../../../helper/test_data.dart';

void main() {
  testWidgets('menampilkan loading, lalu daftar course', (tester) async {
    final repository = FakeCourseRepository(courses: [courseDart, courseFlutter])
      ..listCompleter = Completer<List<Course>>();

    await tester.pumpWidget(
      buildTestApp(repository: repository, home: const CourseListPage()),
    );
    await tester.pump();

    expect(find.text('Memuat course...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.listCompleter!.complete(repository.courses);
    await tester.pumpAndSettle();

    expect(find.byType(CourseCard), findsNWidgets(2));
    expect(find.text('Dasar Pemrograman Dart'), findsOneWidget);
    expect(find.text('Flutter untuk Pemula'), findsOneWidget);
  });

  testWidgets('menampilkan state kosong', (tester) async {
    await tester.pumpWidget(
      buildTestApp(repository: FakeCourseRepository(), home: const CourseListPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada course yang tersedia.'), findsOneWidget);
    expect(find.byType(CourseCard), findsNothing);
  });

  testWidgets('menampilkan error koneksi dan bisa mencoba lagi', (tester) async {
    final repository = FakeCourseRepository(courses: [courseDart])
      ..listError = const NetworkFailure();

    await tester.pumpWidget(
      buildTestApp(repository: repository, home: const CourseListPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text(const NetworkFailure().message), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off), findsOneWidget);

    repository.listError = null;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.byType(CourseCard), findsOneWidget);
    expect(find.text(const NetworkFailure().message), findsNothing);
  });

  testWidgets('judul panjang tidak overflow di layar sempit dan font besar',
      (tester) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(360 * 3, 800 * 3);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildTestApp(
        repository: FakeCourseRepository(courses: [courseLongTitle, courseDart]),
        home: const CourseListPage(),
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CourseCard), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}