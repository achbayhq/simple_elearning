import 'dart:async';

import 'package:simple_elearning/core/error/failure.dart';
import 'package:simple_elearning/features/course/data/models/course_model.dart';
import 'package:simple_elearning/features/course/data/models/lesson_model.dart';
import 'package:simple_elearning/features/course/domain/entities/course.dart';
import 'package:simple_elearning/features/course/domain/repositories/course_repository.dart';

const lessonDart1 = LessonModel(
  id: 'c1-l1',
  order: 1,
  title: 'Pengenalan Dart dan Variabel',
  durationSeconds: 600,
  videoUrl: 'https://example.com/c1-l1.mp4',
);

const lessonDart2 = LessonModel(
  id: 'c1-l2',
  order: 2,
  title: 'Fungsi dan Alur Kontrol',
  durationSeconds: 300,
  videoUrl: 'https://example.com/c1-l2.mp4',
);

const courseDart = CourseModel(
  id: 'c1',
  title: 'Dasar Pemrograman Dart',
  description: 'Pelajari fondasi bahasa Dart.',
  thumbnailUrl: 'https://example.com/c1.jpg',
  instructor: 'Rina Wijaya',
  lessonCount: 2,
  lessons: [lessonDart1, lessonDart2],
);

/// Course tanpa lesson, untuk menguji state kosong di halaman detail.
const courseFlutter = CourseModel(
  id: 'c2',
  title: 'Flutter untuk Pemula',
  description: 'Kenali widget, layout, dan navigasi.',
  thumbnailUrl: 'https://example.com/c2.jpg',
  instructor: 'Budi Santoso',
  lessonCount: 0,
);

/// Judul panjang untuk menguji overflow pada kartu.
const courseLongTitle = CourseModel(
  id: 'c3',
  title: 'State Management dengan Riverpod Lanjutan untuk Aplikasi Skala Besar',
  description: 'Materi lanjutan.',
  thumbnailUrl: 'https://example.com/c3.jpg',
  instructor: 'Dewi Lestari',
  lessonCount: 0,
);

class FakeCourseRepository implements CourseRepository {
  FakeCourseRepository({this.courses = const []});

  List<Course> courses;
  Object? listError;
  Object? detailError;
  Completer<List<Course>>? listCompleter;
  int listCalls = 0;

  @override
  Future<List<Course>> getCourses() async {
    listCalls++;
    final completer = listCompleter;
    if (completer != null) return completer.future;

    final error = listError;
    if (error != null) throw error;
    return courses;
  }

  @override
  Future<Course> getCourseDetail(String id) async {
    final error = detailError;
    if (error != null) throw error;

    return courses.firstWhere(
      (c) => c.id == id,
      orElse: () => throw const NotFoundFailure(),
    );
  }
}