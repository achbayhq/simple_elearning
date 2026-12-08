import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../../../core/error/failure.dart';
import '../models/course_model.dart';
import 'course_datasource.dart';
import 'mock_scenario.dart';

class CourseMockDataSource implements CourseDataSource {
  CourseMockDataSource({
    required this.readScenario,
    this.delay = const Duration(milliseconds: 800),
  });

  /// Dibaca setiap request, jadi skenario bisa diganti saat aplikasi berjalan.
  final MockScenario Function() readScenario;
  final Duration delay;

  static const _assetPath = 'assets/mock/courses.json';

  @override
  Future<List<CourseModel>> fetchCourses() async {
    await _simulate();
    if (readScenario() == MockScenario.empty) return const [];

    final courses = await _loadAll();
    // Meniru kontrak API: endpoint list tidak mengirim lessons.
    return courses.map((c) => c.copyWith(lessons: const [])).toList();
  }

  @override
  Future<CourseModel> fetchCourseDetail(String id) async {
    await _simulate();

    final courses = await _loadAll();
    final course = courses.firstWhere(
      (c) => c.id == id,
      orElse: () => throw const NotFoundFailure('Course tidak ditemukan.'),
    );

    if (readScenario() == MockScenario.empty) {
      return course.copyWith(lessonCount: 0, lessons: const []);
    }
    return course;
  }

  Future<void> _simulate() async {
    await Future<void>.delayed(delay);
    switch (readScenario()) {
      case MockScenario.error:
        throw const ServerFailure();
      case MockScenario.offline:
        throw const NetworkFailure();
      case MockScenario.success:
      case MockScenario.empty:
        break;
    }
  }

  Future<List<CourseModel>> _loadAll() async {
    final raw = await rootBundle.loadString(_assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return (json['data'] as List<dynamic>)
        .map((e) => CourseModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}