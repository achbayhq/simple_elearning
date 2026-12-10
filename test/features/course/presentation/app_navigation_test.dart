import 'package:flutter_test/flutter_test.dart';

import '../../../helper/test_app.dart';
import '../../../helper/test_data.dart';

void main() {
  testWidgets('list -> detail -> kembali ke list', (tester) async {
    setScreenSize(tester);
    final repository = FakeCourseRepository(
      courses: [courseDart, courseFlutter],
    );

    await tester.pumpWidget(buildTestApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Daftar Course'), findsOneWidget);

    await tester.tap(find.text('Dasar Pemrograman Dart'));
    await tester.pumpAndSettle();

    expect(find.text('Detail Course'), findsOneWidget);
    expect(find.text('Daftar Lesson (2)'), findsOneWidget);
    expect(find.text('Pengenalan Dart dan Variabel'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Daftar Course'), findsOneWidget);
  });
}
