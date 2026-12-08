import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:simple_elearning/features/course/data/models/course_model.dart';

void main() {
  late List<dynamic> raw;

  setUp(() {
    final file = File('assets/mock/courses.json');
    raw = (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['data']
        as List<dynamic>;
  });

  Map<String, dynamic> firstCourse() =>
      Map<String, dynamic>.from(raw.first as Map<String, dynamic>);

  test('courses.json terparse: 4 course, lesson sesuai lessonCount dan terurut', () {
    final courses = raw
        .map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
        .toList();

    expect(courses.length, 4);
    for (final c in courses) {
      expect(c.lessons.length, c.lessonCount);
      final orders = c.lessons.map((l) => l.order).toList();
      expect(orders, [...orders]..sort());
    }
  });

  test('lessons opsional: default list kosong, lessonCount tetap terbaca', () {
    final json = firstCourse()..remove('lessons');
    final course = CourseModel.fromJson(json);

    expect(course.lessons, isEmpty);
    expect(course.lessonCount, 3);
  });

  test('field wajib hilang memicu TypeError', () {
    final json = firstCourse()..remove('title');

    expect(() => CourseModel.fromJson(json), throwsA(isA<TypeError>()));
  });
}