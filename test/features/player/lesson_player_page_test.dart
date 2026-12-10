import 'package:flutter_test/flutter_test.dart';
import 'package:simple_elearning/features/player/presentation/pages/lesson_player_page.dart';

import '../../helper/test_app.dart';
import '../../helper/test_data.dart';

void main() {
  testWidgets('lesson yang tidak ada menampilkan pesan tanpa membuat player',
      (tester) async {
    await tester.pumpWidget(
      buildTestApp(
        repository: FakeCourseRepository(courses: [courseDart]),
        home: const LessonPlayerPage(courseId: 'c1', lessonId: 'tidak-ada'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lesson tidak ditemukan.'), findsOneWidget);
  });
}